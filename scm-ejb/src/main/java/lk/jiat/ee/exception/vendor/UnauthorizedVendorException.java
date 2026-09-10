package lk.jiat.ee.exception.vendor;

public class UnauthorizedVendorException extends RuntimeException {
    public UnauthorizedVendorException(String message) {
        super(message);
    }
}
