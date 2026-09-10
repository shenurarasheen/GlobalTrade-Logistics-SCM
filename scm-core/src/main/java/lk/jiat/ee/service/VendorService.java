package lk.jiat.ee.service;

import jakarta.ejb.Local;
import lk.jiat.ee.dto.DispatchReadyDTO;
import lk.jiat.ee.dto.InvoiceUploadDTO;
import lk.jiat.ee.dto.VendorDTO;
import lk.jiat.ee.dto.VendorEvaluationDTO;
import lk.jiat.ee.entity.CustomsDocument;
import lk.jiat.ee.entity.Shipment;

import java.util.List;

@Local
public interface VendorService {
    List<VendorDTO> getAllVendors();
    List<Shipment> getOrderForCurrentVendor();
    Shipment acknowledgeOrder(int shipmentId);
    CustomsDocument uploadCommercialInvoice(InvoiceUploadDTO dto);
    Shipment markReadyForPickup(DispatchReadyDTO dto);
    List<VendorEvaluationDTO> getVendorEvaluations();
}
