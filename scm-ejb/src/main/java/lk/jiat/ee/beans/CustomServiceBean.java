package lk.jiat.ee.beans;

import jakarta.annotation.security.DeclareRoles;
import jakarta.annotation.security.RolesAllowed;
import jakarta.ejb.Schedule;
import jakarta.ejb.Stateless;
import jakarta.ejb.TransactionAttribute;
import jakarta.ejb.TransactionAttributeType;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.jiat.ee.dto.CustomsDocumentDTO;
import lk.jiat.ee.entity.*;
import lk.jiat.ee.exception.custom.CustomDocumentNotFoundException;
import lk.jiat.ee.exception.custom.InvalidDeclaredValueException;
import lk.jiat.ee.exception.shipment.ShipmentNotFoundException;
import lk.jiat.ee.exception.shipment.ShipmentStatusNotFoundException;
import lk.jiat.ee.interceptors.AuditLog;
import lk.jiat.ee.service.CustomService;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Stateless
@DeclareRoles({"CUSTOM_AGENT", "ADMIN"})
public class CustomServiceBean implements CustomService {

    public static final int STATUS_CUSTOMS_HOLD = 6;

    @PersistenceContext(name = "GlobalTradePU")
    private EntityManager em;

    @Override
    @AuditLog
    @RolesAllowed("CUSTOM_AGENT")
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public CustomsDocument uploadDocument(CustomsDocumentDTO dto) {
        Shipment shipment = em.find(Shipment.class, dto.shipmentId());
        if (shipment == null) {
            throw new ShipmentNotFoundException("Shipment not found with ID: " + dto.shipmentId());
        }

        CustomsDocument doc = new CustomsDocument();
        doc.setShipment(shipment);
        doc.setDocumentType(DocumentType.valueOf(dto.documentType()));
        doc.setClearanceStatus(ClearanceStatus.PENDING);
        doc.setExpirationDate(convertStringToDate(dto.expirationDate()));

        em.persist(doc);
        return doc;
    }

    @Override
    @AuditLog
    @RolesAllowed("CUSTOM_AGENT")
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public CustomsDocument updateDocumentStatus(int documentId, String status) {
        CustomsDocument doc = em.find(CustomsDocument.class, documentId);
        if (doc == null) {
            throw new CustomDocumentNotFoundException("Document with ID: " + documentId + " not found");
        }
        doc.setClearanceStatus(ClearanceStatus.valueOf(status.trim()));
        em.merge(doc);
        return doc;
    }

    @Override
    @RolesAllowed({"CUSTOM_AGENT", "ADMIN"})
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public List<CustomsDocument> getDocumentByShipmentId(int shipmentId) {
        return em.createNamedQuery("CustomsDocument.findDocsByShipmentId", CustomsDocument.class)
                .setParameter("id", shipmentId)
                .getResultList();
    }

    @Override
    @RolesAllowed({"CUSTOM_AGENT", "ADMIN"})
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public List<Shipment> getShipmentsPendingCustom() {
        return em.createNamedQuery("Shipment.findCustomPendingShipments", Shipment.class)
                .getResultList();
    }

    @Override
    @AuditLog
    @RolesAllowed({"CUSTOM_AGENT", "ADMIN"})
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public List<CustomsDocument> getAllCustomsDocuments() {
        return em.createNamedQuery("CustomsDocument.getAll", CustomsDocument.class)
                .getResultList();
    }

    @Override
    @RolesAllowed({"CUSTOM_AGENT", "ADMIN"})
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public List<CustomsDocument> getAllCustomsDocumentsByStatus(String status) {
        ClearanceStatus clearanceStatus = ClearanceStatus.valueOf(status);
        return em.createNamedQuery("CustomsDocument.findByStatus", CustomsDocument.class)
                .setParameter("status", clearanceStatus)
                .getResultList();
    }

    @Override
    @AuditLog
    @RolesAllowed("CUSTOM_AGENT")
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Map<String, Object> calculateDuty(int shipmentId, String hsCode, BigDecimal declaredValue) {
        if (declaredValue == null || declaredValue.compareTo(BigDecimal.ZERO) <= 0) {
            throw new InvalidDeclaredValueException("Declared value must be greater than or equal to zero");
        }

        double dutyRate;
        if (hsCode.startsWith("84") || hsCode.startsWith("85")) { // Electronics / Machinery
            dutyRate = 0.075; // 7.5%
        } else if (hsCode.startsWith("30")) { // Pharmaceuticals
            dutyRate = 0.020; // 2.0%
        } else if (hsCode.startsWith("22")) { // Beverages & Spirits
            dutyRate = 0.200; // 20.0%
        } else {
            dutyRate = 0.050; // 5.0% General base tariff
        }

        BigDecimal dutyAmount = declaredValue.multiply(BigDecimal.valueOf(dutyRate)).setScale(2, RoundingMode.HALF_UP);
        BigDecimal vatAmount = declaredValue.add(dutyAmount).multiply(BigDecimal.valueOf(0.15)).setScale(2, RoundingMode.HALF_UP); // 15% VAT
        BigDecimal totalPayable = dutyAmount.add(vatAmount);

        Map<String, Object> breakdown = new HashMap<>();
        breakdown.put("shipmentId", shipmentId);
        breakdown.put("hsCode", hsCode);
        breakdown.put("declaredValue", declaredValue);
        breakdown.put("dutyRate", (dutyRate * 100) + "%");
        breakdown.put("dutyAmount", dutyAmount);
        breakdown.put("vatAmount", vatAmount);
        breakdown.put("totalDutiesPayable", totalPayable);

        return breakdown;
    }

    @Override
    @RolesAllowed("CUSTOM_AGENT")
    @Schedule(hour = "0", minute = "0", second = "0", persistent = true, info = "DailyDocumentExpirationScanner")
    @TransactionAttribute(TransactionAttributeType.REQUIRES_NEW)
    public void scanAndFlagExpiredDocuments() {
        List<CustomsDocument> expiredDocuments = em.createNamedQuery("CustomsDocument.findExpiredDocs", CustomsDocument.class)
                .setParameter("status1", ClearanceStatus.PENDING)
                .setParameter("status2", ClearanceStatus.UNDER_REVIEW)
                .setParameter("today", new Date())
                .getResultList();
        if (expiredDocuments.isEmpty()) return;
        for (CustomsDocument cd : expiredDocuments) {
            cd.setClearanceStatus(ClearanceStatus.EXPIRED);
            em.merge(cd);

            Shipment shipment = cd.getShipment();
            if (shipment != null && !"CUSTOMS_HOLD".equals(shipment.getShipmentStatus().getName())) {
                shipment.setShipmentStatus(getShipmentStatus(STATUS_CUSTOMS_HOLD));
                shipment.setLastUpdated(new Date());
                em.merge(shipment);
            }
            ShipmentTrackingLog auditLog = new ShipmentTrackingLog(
                    shipment,
                    shipment.getDestinationCountry(),
                    PerformedAction.UPDATE_STATUS,
                    getShipmentStatus(STATUS_CUSTOMS_HOLD).getName()
            );
            em.persist(auditLog);
        }
    }

    private ShipmentStatus getShipmentStatus(int shipmentStatusId) {
        ShipmentStatus status = em.getReference(ShipmentStatus.class, shipmentStatusId);
        if (status == null) {
            throw new ShipmentStatusNotFoundException("ShipmentStatus with id " + shipmentStatusId + " not found");
        }
        return status;
    }

    private Date convertStringToDate(String date) {
        if (date == null || date.trim().isEmpty()) {
            return null;
        }
        LocalDate localDate = LocalDate.parse(date.trim());
        return java.sql.Date.valueOf(localDate);
    }

}
