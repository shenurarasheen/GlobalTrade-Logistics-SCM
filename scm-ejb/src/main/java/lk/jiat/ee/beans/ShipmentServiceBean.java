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
import lk.jiat.ee.entity.Shipment;
import lk.jiat.ee.entity.ShipmentStatus;
import lk.jiat.ee.entity.Vendor;
import lk.jiat.ee.service.ShipmentService;

import java.util.Date;
import java.util.List;
import java.util.UUID;

@Stateless
@DeclareRoles({"LOGISTIC_COORDINATOR","ADMIN"})
public class ShipmentServiceBean implements ShipmentService {

    @PersistenceContext(name = "GlobalTradePU")
    private EntityManager em;

    // Shipping Statuses
    public static final int STATUS_CREATED = 1;
    public static final int STATUS_DISPATCHED = 2;
    public static final int STATUS_IN_TRANSIT = 3;
    public static final int STATUS_PORT_OF_ENTRY = 4;
    public static final int STATUS_CUSTOM_CLEARED = 5;
    public static final int STATUS_CUSTOM_HOLD = 6;
    public static final int STATUS_DELIVERED = 7;
    public static final int STATUS_DELAYED = 8;
    public static final int STATUS_CANCELLED = 9;

    @Override
    @RolesAllowed("LOGISTIC_COORDINATOR")
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Shipment createShipment(CreateShipmentDTO dto) {
        Shipment shipment = Shipment.builder()
                .trackingNo("TRK-" + UUID.randomUUID().toString().substring(0, 8))
                .vendor(getVendorById(dto.vendorId()))
                .originCountry(dto.originCountry())
                .destinationCountry(dto.destinationCountry())
                .shipmentStatus(getShipmentStatus(STATUS_CREATED))
                .estimateDelivery(dto.estimateDelivery())
                .lastUpdated(new Date()).build();
        em.persist(shipment);
        return shipment;
    }

    @Override
    @RolesAllowed("LOGISTIC_COORDINATOR")
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Shipment updateRoute(int shipmentId, UpdateRouteDTO dto) {
        Shipment shipment = em.find(Shipment.class, shipmentId);
        if (shipment == null) {
            throw new IllegalArgumentException("Shipment with id " + shipmentId + " does not exist");
        }
        if (shipment.getShipmentStatus().getName().equals("DELIVERED")) {
            throw new IllegalStateException("Cannot alter shipment status for delivered shipments.");
        }
        shipment.setDestinationCountry(dto.destinationCountry());
        shipment.setEstimateDelivery(dto.estimateDelivery());

        return em.merge(shipment);
    }

    @Override
    @RolesAllowed("LOGISTIC_COORDINATOR")
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Shipment updateStatus(int shipmentId, int newStatusId) {
        Shipment shipment = em.find(Shipment.class, shipmentId);
        if (shipment == null) {
            throw new IllegalArgumentException("Shipment with id " + shipmentId + " does not exist");
        }
        shipment.setShipmentStatus(getShipmentStatus(newStatusId));
        return em.merge(shipment);
    }

    @Override
    public Shipment findByTrackingNo(String trackingNo) {
        return em.createNamedQuery("Shipment.findByTrackingNo", Shipment.class)
                .setParameter("trackingNo", trackingNo)
                .getSingleResult();
    }

    @Override
    public List<Shipment> getAllActiveShipments() {
        return em.createNamedQuery("Shipment.findAllActiveShipments", Shipment.class)
                .getResultList();
    }

    @Override
    @Schedule(hour = "*", minute = "*/15", persistent = false)
    public void checkAndFlagDelayedShipments() {
        List<Shipment> shipments = getAllActiveShipments();
        Date today = new Date();
        for (Shipment s: shipments) {

            boolean isPendingTransit = s.getShipmentStatus().getName().equals("IN_TRANSIT") ||
                    s.getShipmentStatus().getName().equals("DISPATCHED") ||
                    s.getShipmentStatus().getName().equals("PORT_OF_ENTRY");

            if (s.getEstimateDelivery() != null && s.getEstimateDelivery().before(today) && isPendingTransit) {
                s.setShipmentStatus(getShipmentStatus(STATUS_DELAYED));
                em.merge(s);
            }
        }
    }

    @Override
    public Vendor getVendorById(int id) {
        return em.find(Vendor.class, id);
    }

    @Override
    public ShipmentStatus getShipmentStatus(int shipmentId) {
        return switch (shipmentId) {
            case STATUS_CREATED -> new ShipmentStatus("CREATED");
            case STATUS_DISPATCHED -> new ShipmentStatus("DISPATCHED");
            case STATUS_IN_TRANSIT -> new ShipmentStatus("IN_TRANSIT");
            case STATUS_PORT_OF_ENTRY -> new ShipmentStatus("PORT_OF_ENTRY");
            case STATUS_CUSTOM_CLEARED ->  new ShipmentStatus("CUSTOM_CLEARED");
            case STATUS_CUSTOM_HOLD -> new ShipmentStatus("CUSTOM_HOLD");
            case STATUS_DELIVERED -> new ShipmentStatus("DELIVERED");
            case STATUS_DELAYED -> new ShipmentStatus("DELAYED");
            case STATUS_CANCELLED -> new ShipmentStatus("CANCELLED");
            default -> new ShipmentStatus("UNKNOWN");
        };
    }

}
