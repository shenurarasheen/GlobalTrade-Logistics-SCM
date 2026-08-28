package lk.jiat.ee.exception;

import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import jakarta.ws.rs.ext.ExceptionMapper;
import jakarta.ws.rs.ext.Provider;
import lk.jiat.ee.dto.ErrorResponse;
import lk.jiat.ee.exception.custom.CustomDocumentNotFoundException;
import lk.jiat.ee.exception.custom.InvalidDeclaredValueException;
import lk.jiat.ee.exception.shipment.ShipmentStatusNotFoundException;

@Provider
public class GlobalCustomExceptionMapper implements ExceptionMapper<Throwable> {

    @Override
    public Response toResponse(Throwable exception) {
        Response.Status status;

        if (exception instanceof CustomDocumentNotFoundException) {
            status = Response.Status.NOT_FOUND;
        } else if (exception instanceof ShipmentStatusNotFoundException) {
            status = Response.Status.NOT_FOUND;
        }else if (exception instanceof InvalidDeclaredValueException) {
            status = Response.Status.BAD_REQUEST;
        }else {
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
