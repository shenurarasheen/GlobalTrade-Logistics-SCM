package lk.jiat.ee.dto;

public record InvoiceUploadDTO(
        int shipmentId,
        String documentType,
        String expirationDate
)
{}
