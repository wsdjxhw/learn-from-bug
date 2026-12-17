package com.learnfrombug.backend.controller.judge;

import com.learnfrombug.backend.service.judge.JudgeService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 练习与判题接口。提供公开样例运行、代码提交、结果查询和复盘入口。
 * 按契约登记路由并提取路径参数。请求体、登录状态和成功响应随业务实现接入。
 */
@RestController
@RequestMapping("/api")
public class JudgeController {
    private final JudgeService service;

    /**
     * 通过构造器接收服务层，由 Spring 管理实例。
     *
     * @param service 当前模块的业务服务
     */
    public JudgeController(JudgeService service) {
        this.service = service;
    }

    /**
     * 运行指定题目的公开样例。
     *
     * @param problemId 题目编号，按 API 契约保留为字符串
     */
    @PostMapping("/problems/{id}/runs")
    public void runPublicCases(@PathVariable("id") String problemId) {
        service.runPublicCases(problemId);
    }

    /**
     * 接收代码提交。
     *
     * @param problemId 题目编号，按 API 契约保留为字符串
     */
    @PostMapping("/problems/{id}/submissions")
    public void submit(@PathVariable("id") String problemId) {
        service.submit(problemId);
    }

    /**
     * 读取提交详情，用于刷新和查看历史。
     *
     * @param submissionId 提交编号，按 API 契约保留为字符串
     */
    @GetMapping("/submissions/{id}")
    public void getSubmission(@PathVariable("id") String submissionId) {
        service.getSubmission(submissionId);
    }

    /**
     * 读取判题状态，供页面轮询。
     *
     * @param submissionId 提交编号，按 API 契约保留为字符串
     */
    @GetMapping("/submissions/{id}/status")
    public void getSubmissionStatus(@PathVariable("id") String submissionId) {
        service.getSubmissionStatus(submissionId);
    }

    /**
     * 读取本次提交对应版本的复盘。
     *
     * @param submissionId 提交编号，按 API 契约保留为字符串
     */
    @GetMapping("/submissions/{id}/review")
    public void getReview(@PathVariable("id") String submissionId) {
        service.getReview(submissionId);
    }
}
