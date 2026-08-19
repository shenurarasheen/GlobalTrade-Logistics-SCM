package lk.jiat.ee.dto;

import java.util.Date;

public record UpdateRouteDTO (
        String destinationCountry,
        Date estimateDelivery
) {}
