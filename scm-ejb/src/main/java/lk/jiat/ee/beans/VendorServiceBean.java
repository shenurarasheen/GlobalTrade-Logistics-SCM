package lk.jiat.ee.beans;

import jakarta.annotation.security.DeclareRoles;
import jakarta.annotation.security.RolesAllowed;
import jakarta.ejb.Stateless;
import jakarta.ejb.TransactionAttribute;
import jakarta.ejb.TransactionAttributeType;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.jiat.ee.dto.VendorDTO;
import lk.jiat.ee.entity.Vendor;
import lk.jiat.ee.service.VendorService;

import java.util.List;

@Stateless
@DeclareRoles({"VENDOR","LOGISTIC_COORDINATOR"})
public class VendorServiceBean implements VendorService {

    @PersistenceContext
    private EntityManager em;

    @Override
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    @RolesAllowed({"VENDOR","LOGISTIC_COORDINATOR"})
    public List<VendorDTO> getAllVendors() {
        List<Vendor> vendors = em.createNamedQuery("Vendor.getAllVendors", Vendor.class)
                .getResultList();
        return vendors.stream()
                .map(vendor ->
                        new VendorDTO(vendor.getId(), vendor.getCompanyName(), vendor.getCountryCode()))
                .toList();
    }
}
