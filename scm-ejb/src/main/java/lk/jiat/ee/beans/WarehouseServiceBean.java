package lk.jiat.ee.beans;

import jakarta.annotation.security.DeclareRoles;
import jakarta.annotation.security.RolesAllowed;
import jakarta.ejb.*;
import jakarta.persistence.EntityManager;
import jakarta.persistence.LockModeType;
import jakarta.persistence.PersistenceContext;
import lk.jiat.ee.dto.DispatchDTO;
import lk.jiat.ee.dto.InboundIntakeDTO;
import lk.jiat.ee.dto.NotifyStockFillingDTO;
import lk.jiat.ee.dto.StockAdjustmentDTO;
import lk.jiat.ee.entity.*;
import lk.jiat.ee.service.WarehouseService;

import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Singleton
@Startup
@DeclareRoles({"WAREHOUSE_MANAGER", "ADMIN"})
public class WarehouseServiceBean implements WarehouseService {

    @PersistenceContext
    private EntityManager em;

    @Override
    @RolesAllowed("WAREHOUSE_MANAGER")
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Inventory processInboundIntake(InboundIntakeDTO dto) {
        try {
            List<Inventory> inventoryItems = em.createNamedQuery("Inventory.findInventoryBySku", Inventory.class)
                    .setParameter("sku", dto.itemSku().trim())
                    .setLockMode(LockModeType.PESSIMISTIC_WRITE)
                    .getResultList();
            if (inventoryItems.isEmpty()) {
                Inventory newItem = new Inventory();
                newItem.setItemSku(dto.itemSku().trim());
                newItem.setItemName(dto.itemName().trim());
                newItem.setQuantityOnHand(dto.receivedQuantity());
                newItem.setReorderThreshold(dto.reorderThreshold());
                newItem.setWarehouseLocation(dto.warehouseLocation());

                em.persist(newItem);
                return newItem;
            } else {
                Inventory inventoryItem = inventoryItems.get(0);
                inventoryItem.setQuantityOnHand(inventoryItem.getQuantityOnHand() + dto.receivedQuantity());
                if (dto.warehouseLocation() != null && !dto.warehouseLocation().trim().isEmpty()) {
                    inventoryItem.setWarehouseLocation(dto.warehouseLocation().trim());
                }
                return inventoryItem;
            }
        } catch (Exception e) {
            throw new RuntimeException("Error occurred while processing Inbound Intake: ", e);
        }
    }

    @Override
    @RolesAllowed({"WAREHOUSE_MANAGER", "ADMIN"})
    @TransactionAttribute(TransactionAttributeType.SUPPORTS)
    public List<Inventory> getInventory(String location) {
        try {
            if (location != null && !location.trim().isEmpty()) {
                return em.createNamedQuery("Inventory.findByLocation", Inventory.class)
                        .setParameter("location", location.trim())
                        .getResultList();
            }
            return em.createNamedQuery("Inventory.findAll", Inventory.class).getResultList();
        } catch (Exception e) {
            throw new RuntimeException("Error occurred while processing Inbound Intake: ", e);
        }
    }

    @Override
    @RolesAllowed("WAREHOUSE_MANAGER")
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Inventory adjustStock(StockAdjustmentDTO dto) {
        try {
            Inventory inventoryItem = em.find(Inventory.class, dto.inventoryId());
            if (inventoryItem == null) {
                throw new IllegalArgumentException("No inventory item found with id: " + dto.inventoryId());
            }
            int newQty = inventoryItem.getQuantityOnHand() + dto.adjustmentQuantity();
            if (newQty < 0) {
                throw new IllegalStateException("Adjustment failed: Resulting stock cannot be negative.");
            }
            inventoryItem.setQuantityOnHand(newQty);
            return em.merge(inventoryItem);
        } catch (Exception e) {
            throw new RuntimeException("Error occurred while processing Adjust Stock: ", e);
        }
    }

    @Override
    @RolesAllowed("WAREHOUSE_MANAGER")
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Inventory dispatchStock(DispatchDTO dto) {
        try {
            Inventory inventoryItem = em.find(Inventory.class, dto.inventoryId());
            if (inventoryItem == null) {
                throw new IllegalArgumentException("No inventory item found with id: " + dto.inventoryId());
            }
            if (inventoryItem.getQuantityOnHand() < dto.dispatchQuantity()) {
                throw new IllegalStateException("Insufficient inventory. Available: " + inventoryItem.getQuantityOnHand() + ", Requested: " + dto.dispatchQuantity());
            }

            inventoryItem.setQuantityOnHand(inventoryItem.getQuantityOnHand() - dto.dispatchQuantity());
            Inventory merged = em.merge(inventoryItem);

            if (dto.shipmentId() != null) {
                Shipment shipment = em.find(Shipment.class, dto.shipmentId());
                if (shipment != null) {
                    ShipmentStatus dispatchStatus = em.createNamedQuery("ShipmentStatus.findShipmentStatus", ShipmentStatus.class)
                            .setParameter("name", "DISPATCHED")
                            .getSingleResult();
                    shipment.setShipmentStatus(dispatchStatus);
                    shipment.setLastUpdated(new Date());
                    em.merge(shipment);

                    ShipmentTrackingLog log = new ShipmentTrackingLog(
                            shipment,
                            inventoryItem.getWarehouseLocation(),
                            PerformedAction.UPDATE_STATUS,
                            dispatchStatus.getName()
                    );
                    em.persist(log);
                }
            }
            return merged;
        } catch (Exception e) {
            throw new RuntimeException("Error occurred while processing Dispatch Stock: ", e);
        }
    }

    @Override
    @RolesAllowed({"WAREHOUSE_MANAGER","ADMIN"})
    @TransactionAttribute(TransactionAttributeType.SUPPORTS)
    public Map<Integer, NotifyStockFillingDTO> notifyStockFilling() {
        Map<Integer, NotifyStockFillingDTO> map = new HashMap<>();
        try {
            List<Inventory> inventories = em.createNamedQuery("Inventory.findLowerThanThreshold", Inventory.class).getResultList();
            if (inventories.isEmpty()) {
                return null;
            }
            for (Inventory i: inventories) {
                int deficit = i.getReorderThreshold() - i.getQuantityOnHand();
                NotifyStockFillingDTO dto = new NotifyStockFillingDTO(
                        i.getId(),
                        i.getItemSku(),
                        i.getItemName(),
                        i.getQuantityOnHand(),
                        deficit
                );
                map.put(i.getId(), dto);
            }
            return map;
        } catch (Exception e) {
            throw new RuntimeException("Error occurred while checking Stock availability: ", e);
        }
    }

    @Schedule(hour = "2", minute = "0", second = "0", persistent = true)
    @TransactionAttribute(TransactionAttributeType.REQUIRES_NEW)
    public void scheduledStockReplenishmentScan() {
        Map<Integer, NotifyStockFillingDTO> lowStockMap = notifyStockFilling();
        if (!lowStockMap.isEmpty()) {
            lowStockMap.values().forEach(dto ->
                    System.out.printf("[REORDER ALERT] SKU: %s, Current: %d, Deficit: %d%n",
                            dto.sku(), dto.quantityOnHand(), dto.deficit())
            );
        }
    }
}
