package com.learnfrombug.backend.controller.auth;

import com.learnfrombug.backend.service.auth.AuthService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 账号会话接口。接收会话查询、登录和退出请求，将账号规则交给服务层。
 * 按契约登记路由并提取路径参数。请求体、登录状态和成功响应随业务实现接入。
 */
@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private final AuthService service;

    /**
     * 通过构造器接收服务层，由 Spring 管理实例。
     *
     * @param service 当前模块的业务服务
     */
    public AuthController(AuthService service) {
        this.service = service;
    }

    /**
     * 读取当前会话。匿名访问也使用这个入口。
     */
    @GetMapping("/session")
    public void session() {
        service.session();
    }

    /**
     * 接收账号登录请求。
     */
    @PostMapping("/login")
    public void login() {
        service.login();
    }

    /**
     * 接收当前账号的退出请求。
     */
    @PostMapping("/logout")
    public void logout() {
        service.logout();
    }
}
