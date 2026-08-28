package lk.jiat.ee.rest;

import jakarta.annotation.security.RolesAllowed;
import jakarta.ejb.EJB;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import lk.jiat.ee.dto.DispatchDTO;
import lk.jiat.ee.dto.InboundIntakeDTO;
import lk.jiat.ee.dto.NotifyStockFillingDTO;
import lk.jiat.ee.dto.StockAdjustmentDTO;
import lk.jiat.ee.entity.Inventory;
import lk.jiat.ee.service.WarehouseService;

import java.util.List;
import java.util.Map;

@Path("/warehouse")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
@RolesAllowed({"WAREHOUSE_MANAGER", "ADMIN"})
public class WarehouseResource {

    @EJB
    private WarehouseService warehouseService;

    @POST
    @Path("/intake")
    @RolesAllowed("WAREHOUSE_MANAGER")
    public Response processInboundIntake(InboundIntakeDTO dto) {
        Inventory item = warehouseService.processInboundIntake(dto);
        return Response.status(Response.Status.CREATED).entity(item).build();
    }

    @GET
    @Path("/inventory")
    public Response getInventory(@QueryParam("location") String location) {
        List<Inventory> inventoryList = warehouseService.getInventory(location);
        return Response.ok(inventoryList).build();
    }

    @PUT
    @Path("/stock/adjust")
    @RolesAllowed("WAREHOUSE_MANAGER")
    public Response adjustStock(StockAdjustmentDTO dto) {
        Inventory updatedItem = warehouseService.adjustStock(dto);
        return Response.ok(updatedItem).build();
    }

    @POST
    @Path("/dispatch")
    @RolesAllowed("WAREHOUSE_MANAGER")
    public Response dispatchStock(DispatchDTO dto) {
        Inventory item = warehouseService.dispatchStock(dto);
        return Response.ok(item).build();
    }

    @GET
    @Path("/stock/notifications")
    public Response checkStockNotifications() {
        Map<Integer, NotifyStockFillingDTO> notifications = warehouseService.notifyStockFilling();
        if (notifications == null || notifications.isEmpty()) {
            return Response.ok(Map.of("message", "All stock levels are above threshold limits.")).build();
        }
        return Response.ok(notifications).build();
    }
}
