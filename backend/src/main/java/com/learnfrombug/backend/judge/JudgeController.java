package com.learnfrombug.backend.judge;

import com.learnfrombug.backend.web.ApiError;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api")
public class JudgeController {
    @PostMapping("/problems/{id}/runs")
    public ResponseEntity<ApiError> runPublicCases() {
        return ApiError.notImplemented();
    }

    @PostMapping("/problems/{id}/submissions")
    public ResponseEntity<ApiError> submit() {
        return ApiError.notImplemented();
    }

    @GetMapping("/submissions/{id}")
    public ResponseEntity<ApiError> getSubmission() {
        return ApiError.notImplemented();
    }

    @GetMapping("/submissions/{id}/status")
    public ResponseEntity<ApiError> getSubmissionStatus() {
        return ApiError.notImplemented();
    }

    @GetMapping("/submissions/{id}/review")
    public ResponseEntity<ApiError> getReview() {
        return ApiError.notImplemented();
    }
}
