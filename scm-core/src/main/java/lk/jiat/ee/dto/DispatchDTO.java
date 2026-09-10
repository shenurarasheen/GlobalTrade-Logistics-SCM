package lk.jiat.ee.dto;

public record DispatchDTO(
        int inventoryId,
        int dispatchQuantity,
        Integer shipmentId
) {}
