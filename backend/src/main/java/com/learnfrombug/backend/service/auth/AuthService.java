package com.learnfrombug.backend.service.auth;

import com.learnfrombug.backend.service.common.FeatureNotImplementedException;
import org.springframework.stereotype.Service;

/**
 * 账号与会话服务。后续负责账号验证、会话生命周期和 CSRF Token 更新。
 * 当前各入口只报告功能待实现，尚未查询数据库或改变应用状态。
 */
@Service
public class AuthService {
    /**
     * 查询会话并准备 CSRF Token。匿名会话和账号会话按各自规则处理。
     *
     * @throws FeatureNotImplementedException 当前仅保留业务入口
     */
    public void session() {
        throw new FeatureNotImplementedException();
    }

    /**
     * 验证账号和密码。登录成功后更新会话和 CSRF Token。
     *
     * @throws FeatureNotImplementedException 当前仅保留业务入口
     */
    public void login() {
        throw new FeatureNotImplementedException();
    }

    /**
     * 撤销当前会话。会话 Cookie 的清理由控制器处理。
     *
     * @throws FeatureNotImplementedException 当前仅保留业务入口
     */
    public void logout() {
        throw new FeatureNotImplementedException();
    }
}
