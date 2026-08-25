package lk.jiat.ee.service;

import jakarta.ejb.Local;
import lk.jiat.ee.dto.CustomsDocumentDTO;
import lk.jiat.ee.entity.CustomsDocument;
import lk.jiat.ee.entity.Shipment;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@Local
public interface CustomService {
    CustomsDocument uploadDocument(CustomsDocumentDTO dto);
    CustomsDocument updateDocumentStatus(int documentId, String status);
    List<CustomsDocument> getDocumentByShipmentId(int shipmentId);
    List<Shipment> getShipmentsPendingCustom();
    List<CustomsDocument> getAllCustomsDocuments();
    List<CustomsDocument> getAllCustomsDocumentsByStatus(String status);
    Map<String, Object> calculateDuty(int shipmentId, String hsCode, BigDecimal declaredValue);
    void scanAndFlagExpiredDocuments();
}
