package lk.jiat.ee.beans;

import jakarta.annotation.Resource;
import jakarta.annotation.security.DeclareRoles;
import jakarta.annotation.security.RolesAllowed;
import jakarta.ejb.SessionContext;
import jakarta.ejb.Stateless;
import jakarta.ejb.TransactionAttribute;
import jakarta.ejb.TransactionAttributeType;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.jiat.ee.dto.DispatchReadyDTO;
import lk.jiat.ee.dto.InvoiceUploadDTO;
import lk.jiat.ee.dto.VendorDTO;
import lk.jiat.ee.dto.VendorEvaluationDTO;
import lk.jiat.ee.entity.*;
import lk.jiat.ee.exception.shipment.ShipmentNotFoundException;
import lk.jiat.ee.exception.user.UserNotFoundException;
import lk.jiat.ee.exception.vendor.InvalidExpirationException;
import lk.jiat.ee.exception.vendor.UnauthorizedVendorException;
import lk.jiat.ee.exception.vendor.VendorNotFoundException;
import lk.jiat.ee.interceptors.AuditLog;
import lk.jiat.ee.service.VendorService;

import java.time.LocalDate;
import java.util.Date;
import java.util.List;
import java.util.stream.Collectors;

@Stateless
@DeclareRoles({"VENDOR", "LOGISTIC_COORDINATOR"})
public class VendorServiceBean implements VendorService {

    @PersistenceContext
    private EntityManager em;

    @Resource
    private SessionContext sessionContext;

    private Vendor getAuthenticatedVendor() {
        String username = sessionContext.getCallerPrincipal().getName();
        User user = em.createNamedQuery("User.findByUsername", User.class)
                .setParameter("username", username)
                .getSingleResult();
        if (user == null) {
            throw new UserNotFoundException("User not found");
        }
        List<Vendor> vendors = em.createNamedQuery("Vendor.findVendorFromEmail", Vendor.class)
                .setParameter("email", user.getEmail())
                .getResultList();
        if (vendors.isEmpty()) {
            throw new VendorNotFoundException("Access denied: Principal " + user.getEmail() + "is not a registered vendor");
        }
        return vendors.get(0);
    }

    @Override
    @AuditLog
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    @RolesAllowed({"VENDOR", "LOGISTIC_COORDINATOR"})
    public List<VendorDTO> getAllVendors() {
        List<Vendor> vendors = em.createNamedQuery("Vendor.getAllVendors", Vendor.class)
                .getResultList();
        return vendors.stream()
                .map(vendor ->
                        new VendorDTO(vendor.getId(), vendor.getCompanyName(), vendor.getCountryCode()))
                .toList();
    }

    @Override
    @RolesAllowed({"VENDOR", "ADMIN"})
    @TransactionAttribute(TransactionAttributeType.SUPPORTS)
    public List<Shipment> getOrderForCurrentVendor() {
        Vendor vendor = getAuthenticatedVendor();
        return em.createNamedQuery("Shipment.findShipmentByVendor", Shipment.class)
                .setParameter("vendorId", vendor.getId())
                .getResultList();
    }

    @Override
    @AuditLog
    @RolesAllowed("VENDOR")
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Shipment acknowledgeOrder(int shipmentId) {
        Shipment shipment = getValidatedShipment(shipmentId);
        ShipmentStatus ackStatus = em.createNamedQuery("ShipmentStatus.findShipmentStatus", ShipmentStatus.class)
                .setParameter("name", "ACKNOWLEDGED")
                .getSingleResult();
        shipment.setShipmentStatus(ackStatus);
        shipment.setLastUpdated(new Date());
        return em.merge(shipment);
    }

    @Override
    @AuditLog
    @RolesAllowed("VENDOR")
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public CustomsDocument uploadCommercialInvoice(InvoiceUploadDTO dto) {
        Shipment shipment = getValidatedShipment(dto.shipmentId());

        CustomsDocument doc = new CustomsDocument();
        doc.setShipment(shipment);
        doc.setDocumentType(dto.documentType() != null && !dto.documentType().isBlank() ? DocumentType.valueOf(dto.documentType()) : DocumentType.COMMERCIAL_INVOICE);
        doc.setClearanceStatus(ClearanceStatus.PENDING);


        if (dto.expirationDate() != null && !dto.expirationDate().isBlank()) {
            doc.setExpirationDate(convertStringToDate(dto.expirationDate()));
        } else {
            throw new InvalidExpirationException("Expiration date is invalid or empty");
        }

        em.persist(doc);
        return doc;
    }

    @Override
    @AuditLog
    @RolesAllowed("VENDOR")
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Shipment markReadyForPickup(DispatchReadyDTO dto) {
        Shipment shipment = getValidatedShipment(dto.shipmentId());

        ShipmentStatus readyStatus = em.createNamedQuery("ShipmentStatus.findShipmentStatus", ShipmentStatus.class)
                .setParameter("name", "DISPATCHED")
                .getSingleResult();

        shipment.setShipmentStatus(readyStatus);
        shipment.setLastUpdated(new Date());
        return shipment;
    }

    @Override
    @RolesAllowed({"VENDOR", "ADMIN"})
    @TransactionAttribute(TransactionAttributeType.SUPPORTS)
    public List<VendorEvaluationDTO> getVendorEvaluations() {
        Vendor vendor = getAuthenticatedVendor();
        List<VendorEvaluation> evaluations = em.createNamedQuery("VendorEvaluation.findByVendorId", VendorEvaluation.class)
                .setParameter("vendorId", vendor.getId())
                .getResultList();

        return evaluations.stream()
                .map(ve -> new VendorEvaluationDTO(
                        ve.getId(),
                        ve.getVendor().getId(),
                        ve.getVendor().getCompanyName(),
                        ve.getOnTimeDeliveryRate(),
                        ve.getQualityComplianceScore(),
                        ve.getEvaluatedAt()
                ))
                .collect(Collectors.toList());
    }

    private Shipment getValidatedShipment(int shipmentId) {
        Vendor vendor = getAuthenticatedVendor();
        Shipment shipment = em.find(Shipment.class, shipmentId);

        if (shipment == null) {
            throw new ShipmentNotFoundException("Shipment with id " + shipmentId + " not found");
        }
        if (shipment.getVendor().getId() != vendor.getId()) {
            throw new UnauthorizedVendorException("Unauthorized Vendor");
        }
        return shipment;
    }

    private Date convertStringToDate(String date) {
        if (date == null || date.trim().isEmpty()) {
            return null;
        }
        LocalDate localDate = LocalDate.parse(date.trim());
        return java.sql.Date.valueOf(localDate);
    }


}
