package lk.jiat.ee.dto;

public record InboundIntakeDTO(
        String itemSku,
        String itemName,
        int receivedQuantity,
        int reorderThreshold,
        String warehouseLocation,
        boolean isDamaged
) {}
