package lk.jiat.ee.exception.warehouse;

import jakarta.ejb.ApplicationException;

@ApplicationException(rollback = true)
public class InvalidProvidedQuantityException extends RuntimeException {
    public InvalidProvidedQuantityException(String message) {
        super(message);
    }
}
