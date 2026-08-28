package lk.jiat.ee.beans;

import jakarta.annotation.security.DeclareRoles;
import jakarta.annotation.security.RolesAllowed;
import jakarta.ejb.Schedule;
import jakarta.ejb.Stateless;
import jakarta.ejb.TransactionAttribute;
import jakarta.ejb.TransactionAttributeType;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.jiat.ee.dto.CreateShipmentDTO;
import lk.jiat.ee.dto.UpdateRouteDTO;
import lk.jiat.ee.entity.*;
import lk.jiat.ee.exception.shipment.InvalidShipmentStatusException;
import lk.jiat.ee.exception.shipment.ShipmentNotFoundException;
import lk.jiat.ee.interceptors.AuditLog;
import lk.jiat.ee.service.ShipmentService;

import java.time.LocalDate;
import java.util.Date;
import java.util.List;
import java.util.UUID;

@Stateless
@DeclareRoles({"LOGISTIC_COORDINATOR", "ADMIN"})
public class ShipmentServiceBean implements ShipmentService {

    @PersistenceContext(name = "GlobalTradePU")
    private EntityManager em;

    // Shipping Statuses
    public static final int STATUS_CREATED = 1;
    public static final int STATUS_DELAYED = 8;


    @Override
    @AuditLog
    @RolesAllowed("LOGISTIC_COORDINATOR")
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Shipment createShipment(CreateShipmentDTO dto) {
        Shipment shipment = Shipment.builder()
                .trackingNo("TRK-" + UUID.randomUUID().toString().substring(0, 8))
                .vendor(getVendorById(dto.vendorId()))
                .originCountry(dto.originCountry())
                .destinationCountry(dto.destinationCountry())
                .shipmentStatus(getShipmentStatus(STATUS_CREATED))
                .estimateDelivery(convertStringToDate(dto.estimateDelivery()))
                .lastUpdated(new Date()).build();

        em.persist(shipment);
        shipmentTrackingLog(shipment, shipment.getOriginCountry(), PerformedAction.CREATE_SHIPMENT, shipment.getShipmentStatus().getName());
        return shipment;
    }

    @Override
    @AuditLog
    @RolesAllowed("LOGISTIC_COORDINATOR")
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Shipment updateRoute(int shipmentId, UpdateRouteDTO dto) {
        Shipment shipment = em.find(Shipment.class, shipmentId);
        if (shipment == null) {
            throw new ShipmentNotFoundException("Shipment with id " + shipmentId + " not found");
        }
        if (shipment.getShipmentStatus().getName().equals("DELIVERED")) {
            throw new InvalidShipmentStatusException("Cannot alter shipment status for delivered shipments.");
        }
        shipment.setDestinationCountry(dto.destinationCountry());
        shipment.setEstimateDelivery(convertStringToDate(dto.estimateDelivery()));

        shipmentTrackingLog(shipment, dto.currentLocation(), PerformedAction.ASSIGN_ROUTE, shipment.getShipmentStatus().getName());

        return em.merge(shipment);
    }

    @Override
    @AuditLog
    @RolesAllowed("LOGISTIC_COORDINATOR")
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Shipment updateStatus(int shipmentId, int newStatusId, String currentLocation) {
        Shipment shipment = em.find(Shipment.class, shipmentId);
        if (shipment == null) {
            throw new ShipmentNotFoundException("Shipment with id " + shipmentId + " not found");
        }
        shipment.setShipmentStatus(getShipmentStatus(newStatusId));
        shipmentTrackingLog(shipment, currentLocation, PerformedAction.UPDATE_STATUS, shipment.getShipmentStatus().getName());
        return em.merge(shipment);
    }

    @Override
    @RolesAllowed({"LOGISTIC_COORDINATOR","ADMIN"})
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Shipment findByTrackingNo(String trackingNo) {
        Shipment shipment = em.createNamedQuery("Shipment.findByTrackingNo", Shipment.class)
                .setParameter("trackingNo", trackingNo)
                .getSingleResult();
        if (shipment == null) {
            throw new ShipmentNotFoundException("Shipment with trackingNo " + trackingNo + " not found");
        }
        return shipment;
    }

    @Override
    @RolesAllowed({"LOGISTIC_COORDINATOR","ADMIN"})
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public List<Shipment> getAllActiveShipments() {
        return em.createNamedQuery("Shipment.findAllActiveShipments", Shipment.class)
                .getResultList();
    }

    @Override
    @AuditLog
    @Schedule(hour = "*", minute = "*/15", persistent = false)
    public void checkAndFlagDelayedShipments() {
        List<Shipment> shipments = getAllActiveShipments();
        Date today = new Date();
        for (Shipment s : shipments) {

            boolean isPendingTransit = s.getShipmentStatus().getName().equals("IN_TRANSIT") ||
                    s.getShipmentStatus().getName().equals("DISPATCHED") ||
                    s.getShipmentStatus().getName().equals("PORT_OF_ENTRY");

            if (s.getEstimateDelivery() != null && s.getEstimateDelivery().before(today) && isPendingTransit) {
                s.setShipmentStatus(getShipmentStatus(STATUS_DELAYED));
                shipmentTrackingLog(s, "In-Transit Route", PerformedAction.SYSTEM_TIMEOUT, "AUTO_FLAGGED_DELAYED");
                em.merge(s);
            }
        }
    }

    @Override
    public Vendor getVendorById(int id) {
        return em.find(Vendor.class, id);
    }

    @Override
    public ShipmentStatus getShipmentStatus(int shipmentStatusId) {
        return em.getReference(ShipmentStatus.class, shipmentStatusId);
    }

    private void shipmentTrackingLog(Shipment shipment, String location, PerformedAction action, String statusUpdate) {
        ShipmentTrackingLog shipmentTrackingLog = new ShipmentTrackingLog(shipment, location, action, statusUpdate);
        em.persist(shipmentTrackingLog);
    }

    private Date convertStringToDate(String date) {
        if (date == null || date.trim().isEmpty()) {
            return null;
        }
        LocalDate localDate = LocalDate.parse(date.trim());
        return java.sql.Date.valueOf(localDate);
    }


}
