package lk.jiat.ee.exception.custom;

public class CustomDocumentNotFoundException extends RuntimeException {
    public CustomDocumentNotFoundException(String message) {
        super(message);
    }
}
