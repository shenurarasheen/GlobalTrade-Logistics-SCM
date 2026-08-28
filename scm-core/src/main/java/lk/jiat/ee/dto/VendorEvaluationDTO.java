package lk.jiat.ee.dto;

import java.math.BigDecimal;
import java.util.Date;

public record VendorEvaluationDTO(
        int id,
        int vendorId,
        String companyName,
        BigDecimal onTimeDeliveryRate,
        BigDecimal qualityComplianceScore,
        Date evaluatedAt
)
{}
