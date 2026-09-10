package lk.jiat.ee.dto;

public record CreateShipmentDTO (
        int vendorId,
        String originCountry,
        String destinationCountry,
        String estimateDelivery
) {}
