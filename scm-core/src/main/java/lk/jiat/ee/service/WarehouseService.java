package lk.jiat.ee.service;

import jakarta.ejb.Local;
import lk.jiat.ee.dto.DispatchDTO;
import lk.jiat.ee.dto.InboundIntakeDTO;
import lk.jiat.ee.dto.NotifyStockFillingDTO;
import lk.jiat.ee.dto.StockAdjustmentDTO;
import lk.jiat.ee.entity.Inventory;

import java.util.List;
import java.util.Map;

@Local
public interface WarehouseService {
    Inventory processInboundIntake(InboundIntakeDTO dto);
    List<Inventory> getInventory(String location);
    Inventory adjustStock(StockAdjustmentDTO dto);
    Inventory dispatchStock(DispatchDTO dto);
    Map<Integer, NotifyStockFillingDTO> notifyStockFilling();
}
