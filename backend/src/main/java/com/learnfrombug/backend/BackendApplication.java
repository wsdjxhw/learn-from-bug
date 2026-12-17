package com.learnfrombug.backend;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Java 后端的启动入口。
 * Spring 从本包向下扫描控制器、服务和公共配置，普通启动时按配置连接数据库并执行迁移。
 */
@SpringBootApplication
public class BackendApplication {
    /**
     * 启动 Spring Boot 应用，并把命令行参数交给 Spring 处理。
     *
     * @param args 启动参数，可指定端口或启用 scaffold 配置
     */
    public static void main(String[] args) {
        SpringApplication.run(BackendApplication.class, args);
    }
}
