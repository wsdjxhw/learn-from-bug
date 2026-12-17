package com.learnfrombug.backend.problem;

import com.learnfrombug.backend.web.ApiError;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/problems")
public class ProblemController {
    @GetMapping
    public ResponseEntity<ApiError> listProblems() {
        return ApiError.notImplemented();
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiError> getProblem() {
        return ApiError.notImplemented();
    }

    @GetMapping("/{id}/versions/{versionId}")
    public ResponseEntity<ApiError> getProblemVersion() {
        return ApiError.notImplemented();
    }
}
