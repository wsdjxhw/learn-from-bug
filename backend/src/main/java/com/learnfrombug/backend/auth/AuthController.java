package com.learnfrombug.backend.auth;

import com.learnfrombug.backend.web.ApiError;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    @GetMapping("/session")
    public ResponseEntity<ApiError> session() {
        return ApiError.notImplemented();
    }

    @PostMapping("/login")
    public ResponseEntity<ApiError> login() {
        return ApiError.notImplemented();
    }

    @PostMapping("/logout")
    public ResponseEntity<ApiError> logout() {
        return ApiError.notImplemented();
    }
}
