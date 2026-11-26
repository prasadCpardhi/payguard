package com.payguard.common.error;

import org.springframework.http.HttpStatus;

/**
 * Base exception for every business error in PayGuard.
 * Each one carries an HTTP status and a stable, machine-readable error code
 * (for example WALLET_INSUFFICIENT_FUNDS) that clients can rely on.
 */
public class ApiException extends RuntimeException {

    private final HttpStatus status;
    private final String errorCode;

    public ApiException(HttpStatus status, String errorCode, String message) {
        super(message);
        this.status = status;
        this.errorCode = errorCode;
    }

    public HttpStatus getStatus() {
        return status;
    }

    public String getErrorCode() {
        return errorCode;
    }
}
