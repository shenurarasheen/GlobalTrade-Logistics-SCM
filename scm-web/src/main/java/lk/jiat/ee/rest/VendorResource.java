package lk.jiat.ee.rest;

import jakarta.annotation.security.DeclareRoles;
import jakarta.annotation.security.RolesAllowed;
import jakarta.ejb.EJB;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.ws.rs.Consumes;
import jakarta.ws.rs.GET;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import lk.jiat.ee.dto.VendorDTO;
import lk.jiat.ee.service.VendorService;

import java.util.List;

@Path("/vendor")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
@DeclareRoles({"VENDOR", "LOGISTIC_COORDINATOR"})
public class VendorResource {

    @EJB
    private VendorService vendorService;

    @Path("/all")
    @GET
    @RolesAllowed({"VENDOR", "LOGISTIC_COORDINATOR"})
    public Response getAllVendors() {
        System.out.println("getAllVendors()");
        try {
            List<VendorDTO> vendors = vendorService.getAllVendors();
            return Response.ok(vendors).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity("{\"error:\"}" + e.getMessage() + "\"}")
                    .build();
        }
    }

}
