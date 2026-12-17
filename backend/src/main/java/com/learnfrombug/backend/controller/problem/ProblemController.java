package com.learnfrombug.backend.controller.problem;

import com.learnfrombug.backend.service.problem.ProblemService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 题库接口。提供发布题目的列表、当前版本详情和指定版本详情。
 * 按契约登记路由并提取路径参数。请求体、登录状态和成功响应随业务实现接入。
 */
@RestController
@RequestMapping("/api/problems")
public class ProblemController {
    private final ProblemService service;

    /**
     * 通过构造器接收服务层，由 Spring 管理实例。
     *
     * @param service 当前模块的业务服务
     */
    public ProblemController(ProblemService service) {
        this.service = service;
    }

    /**
     * 列出当前已发布的题目。
     */
    @GetMapping
    public void listProblems() {
        service.listProblems();
    }

    /**
     * 读取指定题目的当前版本。
     *
     * @param problemId 题目编号，按 API 契约保留为字符串
     */
    @GetMapping("/{id}")
    public void getProblem(@PathVariable("id") String problemId) {
        service.getProblem(problemId);
    }

    /**
     * 按题目和版本编号读取题面。
     *
     * @param problemId 题目编号，按 API 契约保留为字符串
     * @param versionId 题目版本编号，按 API 契约保留为字符串
     */
    @GetMapping("/{id}/versions/{versionId}")
    public void getProblemVersion(@PathVariable("id") String problemId, @PathVariable("versionId") String versionId) {
        service.getProblemVersion(problemId, versionId);
    }
}
