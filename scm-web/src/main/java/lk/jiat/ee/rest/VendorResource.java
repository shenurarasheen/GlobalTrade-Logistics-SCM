package lk.jiat.ee.rest;

import jakarta.annotation.security.DeclareRoles;
import jakarta.annotation.security.RolesAllowed;
import jakarta.ejb.EJB;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import lk.jiat.ee.dto.DispatchReadyDTO;
import lk.jiat.ee.dto.InvoiceUploadDTO;
import lk.jiat.ee.dto.VendorDTO;
import lk.jiat.ee.dto.VendorEvaluationDTO;
import lk.jiat.ee.entity.CustomsDocument;
import lk.jiat.ee.entity.Shipment;
import lk.jiat.ee.service.VendorService;

import java.util.List;
import java.util.Map;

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
        List<VendorDTO> vendors = vendorService.getAllVendors();
        return Response.ok(vendors).build();
    }

    @GET
    @Path("/orders")
    @RolesAllowed({"VENDOR", "ADMIN"})
    public Response getOrdersForCurrentVendor() {
        List<Shipment> orders = vendorService.getOrderForCurrentVendor();
        return Response.ok(orders).build();
    }

    @POST
    @Path("/orders/{id}/acknowledge")
    @RolesAllowed("VENDOR")
    public Response acknowledgeOrder(@PathParam("id") int shipmentId) {
        Shipment updatedShipment = vendorService.acknowledgeOrder(shipmentId);
        return Response.ok(updatedShipment).build();
    }

    @POST
    @Path("/invoices/upload")
    @RolesAllowed("VENDOR")
    public Response uploadCommercialInvoice(InvoiceUploadDTO dto) {
        if (dto == null || dto.shipmentId() <= 0) {
            return Response.status(Response.Status.BAD_REQUEST)
                    .entity(Map.of("error", "Invalid payload: shipmentId is required.")).build();
        }
        CustomsDocument document = vendorService.uploadCommercialInvoice(dto);
        return Response.status(Response.Status.CREATED).entity(document).build();
    }

    @PUT
    @Path("/orders/{id}/ready")
    @RolesAllowed("VENDOR")
    public Response markReadyForPickup(@PathParam("id") int shipmentId, DispatchReadyDTO dto) {
        if (dto == null || dto.shipmentId() != shipmentId) {
            return Response.status(Response.Status.BAD_REQUEST)
                    .entity(Map.of("error", "URL Path ID does not match request body shipmentId.")).build();
        }
        Shipment dispatchedShipment = vendorService.markReadyForPickup(dto);
        return Response.ok(dispatchedShipment).build();
    }

    @GET
    @Path("/evaluations")
    @RolesAllowed({"VENDOR", "ADMIN"})
    public Response getVendorEvaluations() {
        List<VendorEvaluationDTO> evaluations = vendorService.getVendorEvaluations();
        return Response.ok(evaluations).build();
    }

}
