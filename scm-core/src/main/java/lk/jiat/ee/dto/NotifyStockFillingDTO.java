package lk.jiat.ee.dto;

public record NotifyStockFillingDTO(
        int id,
        String sku,
        String itemName,
        int quantityOnHand,
        int deficit
) {}
