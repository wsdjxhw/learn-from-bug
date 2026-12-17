package com.learnfrombug.backend.controller.common;

import com.learnfrombug.backend.service.common.FeatureNotImplementedException;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

/**
 * 集中处理占位接口的错误响应，供各模块的控制器共用。
 */
@RestControllerAdvice
public class ApiExceptionHandler {
    /**
     * 将服务层的待实现异常转换为统一的 501 响应。
     *
     * @return 含错误码、提示和排查编号的响应
     */
    @ExceptionHandler(FeatureNotImplementedException.class)
    public ResponseEntity<ApiError> handleNotImplemented() {
        return ApiError.notImplemented();
    }
}
