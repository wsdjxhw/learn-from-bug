package com.learnfrombug.backend.controller.common;

import java.util.UUID;

import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;

/**
 * 浏览器 API 的统一错误响应结构。
 *
 * @param code 稳定的错误码，供前端识别错误类型
 * @param message 可在界面展示的简短提示
 * @param requestId 本次错误的排查编号
 */
public record ApiError(String code, String message, String requestId) {
    /**
     * 为占位路由生成 501 响应。每次响应生成独立编号，并禁止缓存，方便逐次核对请求。
     *
     * @return 统一格式的待实现响应
     */
    public static ResponseEntity<ApiError> notImplemented() {
        var error = new ApiError("NOT_IMPLEMENTED", "接口尚未实现", UUID.randomUUID().toString());
        return ResponseEntity.status(HttpStatus.NOT_IMPLEMENTED)
                .cacheControl(CacheControl.noStore())
                .body(error);
    }
}
