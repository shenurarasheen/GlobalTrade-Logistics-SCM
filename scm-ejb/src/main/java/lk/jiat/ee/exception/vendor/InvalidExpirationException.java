package lk.jiat.ee.exception.vendor;

import jakarta.ejb.ApplicationException;

@ApplicationException(rollback = true)
public class InvalidExpirationException extends RuntimeException {
    public InvalidExpirationException(String message) {
        super(message);
    }
}
