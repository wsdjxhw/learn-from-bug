package com.learnfrombug.backend.web;

import java.util.UUID;

import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;

public record ApiError(String code, String message, String requestId) {
    public static ResponseEntity<ApiError> notImplemented() {
        var error = new ApiError("NOT_IMPLEMENTED", "接口尚未实现", UUID.randomUUID().toString());
        return ResponseEntity.status(HttpStatus.NOT_IMPLEMENTED)
                .cacheControl(CacheControl.noStore())
                .body(error);
    }
}
