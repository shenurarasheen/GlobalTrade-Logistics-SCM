package lk.jiat.ee.rest;

import jakarta.annotation.security.RolesAllowed;
import jakarta.ejb.EJB;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import lk.jiat.ee.dto.CustomsDocumentDTO;
import lk.jiat.ee.dto.DutyCalculationDTO;
import lk.jiat.ee.dto.UpdateDocumentStatusDTO;
import lk.jiat.ee.entity.CustomsDocument;
import lk.jiat.ee.entity.Shipment;
import lk.jiat.ee.service.CustomService;

import java.util.List;
import java.util.Map;

@Path("/custom")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
@RolesAllowed({"CUSTOM_AGENT", "ADMIN"})
public class CustomResource {

    @EJB
    private CustomService customService;

    @POST
    @Path("/documents")
    @RolesAllowed("CUSTOM_AGENT")
    public Response uploadDocument(CustomsDocumentDTO dto) {
        CustomsDocument document = customService.uploadDocument(dto);
        return Response.status(Response.Status.CREATED).entity(document).build();
    }

    @PUT
    @Path("/documents/{id}/status")
    @RolesAllowed("CUSTOM_AGENT")
    public Response updateDocumentStatus(@PathParam("id") int documentId, UpdateDocumentStatusDTO dto) {
        CustomsDocument updated = customService.updateDocumentStatus(documentId, dto.status());
        return Response.ok(updated).build();
    }

    @GET
    @Path("/documents")
    public Response getDocuments(@QueryParam("status") String status) {
        List<CustomsDocument> documents;
        if (status != null && !status.trim().isEmpty()) {
            documents = customService.getAllCustomsDocumentsByStatus(status.trim().toUpperCase());
        } else {
            documents = customService.getAllCustomsDocuments();
        }
        return Response.ok(documents).build();
    }

    @GET
    @Path("/shipment/{shipmentId}/documents")
    public Response getDocumentsByShipment(@PathParam("shipmentId") int shipmentId) {
        List<CustomsDocument> docs = customService.getDocumentByShipmentId(shipmentId);
        return Response.ok(docs).build();
    }

    @GET
    @Path("/shipments/pending")
    public Response getShipmentsPendingCustom() {
        List<Shipment> shipments = customService.getShipmentsPendingCustom();
        return Response.ok(shipments).build();
    }

    @POST
    @Path("/calculate-duty")
    @RolesAllowed("CUSTOM_AGENT")
    public Response calculateDuty(DutyCalculationDTO dto) {
        Map<String, Object> breakdown = customService.calculateDuty(
                dto.shipmentId(),
                dto.hsCode(),
                dto.declaredValue()
        );
        return Response.ok(breakdown).build();
    }

    @POST
    @Path("/scan-expired")
    @RolesAllowed({"CUSTOM_AGENT", "ADMIN"})
    public Response triggerManualExpirationScan() {
        customService.scanAndFlagExpiredDocuments();
        return Response.ok(Map.of("message", "Document expiration scan executed successfully.")).build();
    }
}
