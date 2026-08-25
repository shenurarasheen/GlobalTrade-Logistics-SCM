package lk.jiat.ee.rest;

import jakarta.annotation.security.DeclareRoles;
import jakarta.annotation.security.RolesAllowed;
import jakarta.ejb.EJB;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import lk.jiat.ee.dto.CreateShipmentDTO;
import lk.jiat.ee.dto.UpdateRouteDTO;
import lk.jiat.ee.dto.UpdateShipmentStatusDTO;
import lk.jiat.ee.dto.VendorDTO;
import lk.jiat.ee.entity.Shipment;
import lk.jiat.ee.entity.ShipmentStatus;
import lk.jiat.ee.service.ShipmentService;
import lk.jiat.ee.service.ShipmentStatusService;
import lk.jiat.ee.service.VendorService;

import java.util.List;

@Path("/shipment")
@Consumes(MediaType.APPLICATION_JSON)
@Produces(MediaType.APPLICATION_JSON)
@DeclareRoles({"LOGISTIC_COORDINATOR","ADMIN"})
public class ShipmentResource {

    @EJB
    private ShipmentService shipmentService;

    @EJB
    private ShipmentStatusService shipmentStatusService;

    @Path("/create")
    @POST
    @RolesAllowed("LOGISTIC_COORDINATOR")
    public Response createShipment(CreateShipmentDTO dto) {
        try {
            Shipment created = shipmentService.createShipment(dto);
            return Response.status(Response.Status.CREATED)
                    .entity(created).build();
        } catch (Exception e) {
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                    .entity("{\"error:\"}" + e.getMessage() + "\"}").build();
        }
    }

    @Path("/{id}/route")
    @PUT
    @RolesAllowed("LOGISTIC_COORDINATOR")
    public Response updateRoute(@PathParam("id") int shipmentId, UpdateRouteDTO dto) {
        try {
            Shipment shipment = shipmentService.updateRoute(shipmentId, dto);
            return Response.ok(shipment).build();
        } catch (IllegalArgumentException e) {
            return Response.status(Response.Status.NOT_FOUND)
                    .entity("{\"error:\"}" + e.getMessage() + "\"}")
                    .build();
        } catch (IllegalStateException e) {
            return Response.status(Response.Status.CONFLICT)
                    .entity("{\"error:\"}" + e.getMessage() + "\"}")
                    .build();
        }
    }

    @Path("/tracking") // /tracking?no=...
    @GET
    @RolesAllowed({"LOGISTIC_COORDINATOR","ADMIN"})
    public Response trackShipment(@QueryParam("no") String trackingNo) {
        try {
            if (trackingNo != null && !trackingNo.trim().isEmpty()) {
                Shipment shipment = shipmentService.findByTrackingNo(trackingNo);
                return Response.ok(shipment).build();
            }
            List<Shipment> active = shipmentService.getAllActiveShipments();
            return Response.ok(active).build();
        } catch (Exception e) {
            return Response.status(Response.Status.NOT_FOUND)
                    .entity("{\"error:\"}" + e.getMessage() + "\"}")
                    .build();
        }
    }

    @Path("/{id}/status")
    @PUT
    @RolesAllowed("LOGISTIC_COORDINATOR")
    public Response updateStatus(@PathParam("id") int shipmentId, UpdateShipmentStatusDTO dto) {
        try {
            Shipment shipment = shipmentService.updateStatus(shipmentId, dto.shipmentStatusId(), dto.location());
            return Response.ok(shipment).build();
        } catch (Exception e) {
            return Response.status(Response.Status.BAD_REQUEST)
                    .entity("{\"error:\"}" + e.getMessage() + "\"}")
                    .build();
        }
    }

    @Path("/status/all")
    @GET
    public Response getAllShipmentStatus() {
        try {
            List<ShipmentStatus> shipmentStatuses = shipmentStatusService.getShipmentStatusList();
            return Response.ok(shipmentStatuses).build();
        } catch (Exception e) {
            return Response.status(Response.Status.BAD_REQUEST)
                    .entity("{\"error:\"}" + e.getMessage() + "\"}")
                    .build();
        }
    }
}
