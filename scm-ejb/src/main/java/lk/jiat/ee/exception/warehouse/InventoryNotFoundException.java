package lk.jiat.ee.exception.warehouse;

import jakarta.ejb.ApplicationException;

@ApplicationException(rollback = true)
public class InventoryNotFoundException extends RuntimeException {
    public InventoryNotFoundException(String message) {
        super(message);
    }
}
