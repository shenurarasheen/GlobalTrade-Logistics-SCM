package lk.jiat.ee.exception;

import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import jakarta.ws.rs.ext.ExceptionMapper;
import jakarta.ws.rs.ext.Provider;
import lk.jiat.ee.dto.ErrorResponse;
import lk.jiat.ee.exception.shipment.InvalidShipmentStatusException;
import lk.jiat.ee.exception.shipment.ShipmentNotFoundException;
import lk.jiat.ee.exception.user.UserNotFoundException;
import lk.jiat.ee.exception.vendor.InvalidExpirationException;
import lk.jiat.ee.exception.vendor.UnauthorizedVendorException;
import lk.jiat.ee.exception.vendor.VendorNotFoundException;

@Provider
public class GlobalVendorExceptionMapper implements ExceptionMapper<Throwable> {

    @Override
    public Response toResponse(Throwable exception) {
        Response.Status status;

        if (exception instanceof UserNotFoundException) {
            status = Response.Status.NOT_FOUND;
        } else if (exception instanceof VendorNotFoundException) {
            status = Response.Status.NOT_FOUND;
        } else if (exception instanceof UnauthorizedVendorException) {
            status = Response.Status.UNAUTHORIZED;
        } else if (exception instanceof InvalidExpirationException) {
            status = Response.Status.BAD_REQUEST;
        } else {
            status = Response.Status.INTERNAL_SERVER_ERROR;
        }

        ErrorResponse errorResponse = ErrorResponse.of(
                status.getReasonPhrase(),
                exception.getMessage(),
                status.getStatusCode()
        );
        return Response.status(status)
                .type(MediaType.APPLICATION_JSON)
                .entity(errorResponse)
                .build();
    }
}
