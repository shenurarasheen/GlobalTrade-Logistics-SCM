package lk.jiat.ee.service;

import jakarta.ejb.Local;
import lk.jiat.ee.dto.VendorDTO;

import java.util.List;

@Local
public interface VendorService {
    List<VendorDTO> getAllVendors();
}
