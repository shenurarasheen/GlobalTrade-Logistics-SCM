package lk.jiat.ee.rest;

import jakarta.annotation.security.RolesAllowed;
import jakarta.ejb.EJB;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import lk.jiat.ee.dto.CustomsDocumentDTO;
import lk.jiat.ee.dto.DutyCalculationDTO;
import lk.jiat.ee.dto.UpdateDocumentStatusDTO;
import lk.jiat.ee.entity.ClearanceStatus;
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
        try {
            CustomsDocument document = customService.uploadDocument(dto);
            return Response.status(Response.Status.CREATED).entity(document).build();
        } catch (IllegalArgumentException e) {
            return Response.status(Response.Status.BAD_REQUEST)
                    .entity(Map.of("error", e.getMessage())).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", e.getMessage())).build();
        }
    }

    @PUT
    @Path("/documents/{id}/status")
    @RolesAllowed("CUSTOM_AGENT")
    public Response updateDocumentStatus(@PathParam("id") int documentId, UpdateDocumentStatusDTO dto) {
        try {
            CustomsDocument updated = customService.updateDocumentStatus(documentId, dto.status());
            return Response.ok(updated).build();
        } catch (IllegalArgumentException e) {
            return Response.status(Response.Status.BAD_REQUEST)
                    .entity(Map.of("error", e.getMessage())).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", e.getMessage())).build();
        }
    }

    @GET
    @Path("/documents")
    public Response getDocuments(@QueryParam("status") String status) {
        try {
            List<CustomsDocument> documents;
            if (status != null && !status.trim().isEmpty()) {
                documents = customService.getAllCustomsDocumentsByStatus(status.trim().toUpperCase());
            } else {
                documents = customService.getAllCustomsDocuments();
            }
            return Response.ok(documents).build();
        } catch (IllegalArgumentException e) {
            return Response.status(Response.Status.BAD_REQUEST)
                    .entity(Map.of("error", "Invalid status value: " + status)).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", e.getMessage())).build();
        }
    }

    @GET
    @Path("/shipment/{shipmentId}/documents")
    public Response getDocumentsByShipment(@PathParam("shipmentId") int shipmentId) {
        try {
            List<CustomsDocument> docs = customService.getDocumentByShipmentId(shipmentId);
            return Response.ok(docs).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", e.getMessage())).build();
        }
    }

    @GET
    @Path("/shipments/pending")
    public Response getShipmentsPendingCustom() {
        try {
            List<Shipment> shipments = customService.getShipmentsPendingCustom();
            return Response.ok(shipments).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", e.getMessage())).build();
        }
    }

    @POST
    @Path("/calculate-duty")
    @RolesAllowed("CUSTOM_AGENT")
    public Response calculateDuty(DutyCalculationDTO dto) {
        try {
            Map<String, Object> breakdown = customService.calculateDuty(
                    dto.shipmentId(),
                    dto.hsCode(),
                    dto.declaredValue()
            );
            return Response.ok(breakdown).build();
        } catch (IllegalArgumentException e) {
            return Response.status(Response.Status.BAD_REQUEST)
                    .entity(Map.of("error", e.getMessage())).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", e.getMessage())).build();
        }
    }

    @POST
    @Path("/scan-expired")
    @RolesAllowed({"CUSTOM_AGENT", "ADMIN"})
    public Response triggerManualExpirationScan() {
        try {
            customService.scanAndFlagExpiredDocuments();
            return Response.ok(Map.of("message", "Document expiration scan executed successfully.")).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity(Map.of("error", e.getMessage())).build();
        }
    }
}


