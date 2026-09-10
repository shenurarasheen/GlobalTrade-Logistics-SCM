package lk.jiat.ee.exception.shipment;

public class ShipmentStatusNotFoundException extends RuntimeException {
    public ShipmentStatusNotFoundException(String message) {
        super(message);
    }
}
