package com.payguard.common.error;

import static org.assertj.core.api.Assertions.assertThat;

import com.payguard.common.web.CorrelationIdFilter;
import java.util.Map;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.slf4j.MDC;
import org.springframework.core.MethodParameter;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;
import org.springframework.http.ResponseEntity;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.validation.BeanPropertyBindingResult;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.context.request.ServletWebRequest;

class GlobalExceptionHandlerTest {

    private final GlobalExceptionHandler handler = new GlobalExceptionHandler();

    @BeforeEach
    void setCorrelationId() {
        MDC.put(CorrelationIdFilter.MDC_KEY, "corr-12345");
    }

    @AfterEach
    void clearMdc() {
        MDC.clear();
    }

    @Test
    void shouldMapApiExceptionToProblemDetailWithErrorCode() {
        ResponseEntity<ProblemDetail> response = handler.handleApiException(
                new ApiException(HttpStatus.CONFLICT, "WALLET_FROZEN", "Wallet is frozen"));

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.CONFLICT);
        ProblemDetail body = response.getBody();
        assertThat(body).isNotNull();
        assertThat(body.getDetail()).isEqualTo("Wallet is frozen");
        assertThat(body.getProperties())
                .containsEntry("errorCode", "WALLET_FROZEN")
                .containsEntry("correlationId", "corr-12345")
                .containsKey("timestamp");
    }

    @Test
    void shouldHideInternalDetailsForUnexpectedErrors() {
        ResponseEntity<ProblemDetail> response =
                handler.handleUnexpected(new IllegalStateException("db password is secret123"));

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.INTERNAL_SERVER_ERROR);
        ProblemDetail body = response.getBody();
        assertThat(body).isNotNull();
        assertThat(body.getDetail()).doesNotContain("secret123");
        assertThat(body.getProperties()).containsEntry("errorCode", ErrorCodes.INTERNAL_ERROR);
    }

    @Test
    void shouldListFieldErrorsWhenValidationFails() throws Exception {
        BeanPropertyBindingResult bindingResult = new BeanPropertyBindingResult(new Object(), "request");
        bindingResult.addError(new FieldError("request", "email", "must be a well-formed email address"));
        MethodParameter parameter = new MethodParameter(SampleController.class.getDeclaredMethod("create", String.class), 0);
        MethodArgumentNotValidException ex = new MethodArgumentNotValidException(parameter, bindingResult);

        ResponseEntity<Object> response = handler.handleMethodArgumentNotValid(
                ex, new HttpHeaders(), HttpStatus.BAD_REQUEST, new ServletWebRequest(new MockHttpServletRequest()));

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.BAD_REQUEST);
        ProblemDetail body = (ProblemDetail) response.getBody();
        assertThat(body).isNotNull();
        assertThat(body.getProperties()).containsEntry("errorCode", ErrorCodes.VALIDATION_FAILED);
        @SuppressWarnings("unchecked")
        Map<String, String> fieldErrors = (Map<String, String>) body.getProperties().get("fieldErrors");
        assertThat(fieldErrors).containsEntry("email", "must be a well-formed email address");
    }

    static class SampleController {
        void create(String body) {
        }
    }
}
