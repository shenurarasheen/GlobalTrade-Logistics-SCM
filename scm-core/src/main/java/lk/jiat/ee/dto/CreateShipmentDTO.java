package lk.jiat.ee.dto;

import java.util.Date;

public record CreateShipmentDTO (
        int vendorId,
        String originCountry,
        String destinationCountry,
        Date estimateDelivery
) {}
