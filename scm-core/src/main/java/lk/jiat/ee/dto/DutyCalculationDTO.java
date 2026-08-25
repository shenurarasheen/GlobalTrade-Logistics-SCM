package lk.jiat.ee.dto;

import java.math.BigDecimal;

public record DutyCalculationDTO(
        int shipmentId,
        String hsCode,
        BigDecimal declaredValue
) {}
