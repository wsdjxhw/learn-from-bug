package com.learnfrombug.backend.controller.progress;

import com.learnfrombug.backend.service.progress.ProgressService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 个人练习记录接口。提供按题摘要和题内提交历史。
 * 按契约登记路由并提取路径参数。请求体、登录状态和成功响应随业务实现接入。
 */
@RestController
@RequestMapping("/api/me/progress")
public class ProgressController {
    private final ProgressService service;

    /**
     * 通过构造器接收服务层，由 Spring 管理实例。
     *
     * @param service 当前模块的业务服务
     */
    public ProgressController(ProgressService service) {
        this.service = service;
    }

    /**
     * 列出当前账号的题目练习摘要。
     */
    @GetMapping
    public void listProgress() {
        service.listProgress();
    }

    /**
     * 列出当前账号在指定题目下的提交历史。
     *
     * @param problemId 题目编号，按 API 契约保留为字符串
     */
    @GetMapping("/{problemId}/submissions")
    public void listProblemSubmissions(@PathVariable("problemId") String problemId) {
        service.listProblemSubmissions(problemId);
    }
}
