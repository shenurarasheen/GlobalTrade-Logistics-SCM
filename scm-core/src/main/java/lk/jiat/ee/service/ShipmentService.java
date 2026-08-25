package lk.jiat.ee.service;

import jakarta.ejb.Local;
import lk.jiat.ee.dto.CreateShipmentDTO;
import lk.jiat.ee.dto.UpdateRouteDTO;
import lk.jiat.ee.entity.Shipment;
import lk.jiat.ee.entity.ShipmentStatus;
import lk.jiat.ee.entity.Vendor;

import java.util.List;

@Local
public interface ShipmentService {
    Shipment createShipment(CreateShipmentDTO dto);
    Shipment updateRoute(int shipmentId, UpdateRouteDTO dto);
    Shipment updateStatus(int shipmentId, int newStatusId, String currentLocation);
    Shipment findByTrackingNo(String trackingNo);
    List<Shipment> getAllActiveShipments();
    void checkAndFlagDelayedShipments();
    Vendor getVendorById(int id);
    ShipmentStatus getShipmentStatus(int shipmentId);
}
