package lk.jiat.ee.service;

import jakarta.ejb.Local;
import lk.jiat.ee.entity.ShipmentStatus;

import java.util.List;

@Local
public interface ShipmentStatusService {
    List<ShipmentStatus> getShipmentStatusList();
}
