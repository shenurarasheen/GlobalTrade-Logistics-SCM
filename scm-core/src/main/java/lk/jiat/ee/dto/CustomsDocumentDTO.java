package lk.jiat.ee.dto;

import java.util.Date;

public record CustomsDocumentDTO(
        int shipmentId,
        String documentType,
        String expirationDate
) {
}
