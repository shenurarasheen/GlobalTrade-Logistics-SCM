package lk.jiat.ee.dto;

public record ErrorResponse(
        String error,
        String message,
        int status,
        long timeStamp
) {
    public static ErrorResponse of(String error, String message, int status) {
        return new ErrorResponse(error, message, status, System.currentTimeMillis());
    }
}
