package com.learnfrombug.backend.progress;

import com.learnfrombug.backend.web.ApiError;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/me/progress")
public class ProgressController {
    @GetMapping
    public ResponseEntity<ApiError> listProgress() {
        return ApiError.notImplemented();
    }

    @GetMapping("/{problemId}/submissions")
    public ResponseEntity<ApiError> listProblemSubmissions() {
        return ApiError.notImplemented();
    }
}
