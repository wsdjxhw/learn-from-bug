package com.learnfrombug.backend.service.judge;

import com.learnfrombug.backend.service.common.FeatureNotImplementedException;
import org.springframework.stereotype.Service;

/**
 * 练习与判题服务。负责提交规则、判题任务入队及结果读取。
 * 当前各入口只报告功能待实现，尚未查询数据库或改变应用状态。
 */
@Service
public class JudgeService {
    /**
     * 校验题目版本并调用沙箱运行公开样例。单次运行结果直接返回。
     *
     * @param problemId 题目编号，按 API 契约保留为字符串
     * @throws FeatureNotImplementedException 当前仅保留业务入口
     */
    public void runPublicCases(String problemId) {
        throw new FeatureNotImplementedException();
    }

    /**
     * 校验版本和幂等键。同一事务保存提交并创建判题任务。
     *
     * @param problemId 题目编号，按 API 契约保留为字符串
     * @throws FeatureNotImplementedException 当前仅保留业务入口
     */
    public void submit(String problemId) {
        throw new FeatureNotImplementedException();
    }

    /**
     * 校验提交归属，读取代码、固定版本和判题结果。
     *
     * @param submissionId 提交编号，按 API 契约保留为字符串
     * @throws FeatureNotImplementedException 当前仅保留业务入口
     */
    public void getSubmission(String submissionId) {
        throw new FeatureNotImplementedException();
    }

    /**
     * 校验提交归属，返回当前阶段、用例摘要和判题结果。
     *
     * @param submissionId 提交编号，按 API 契约保留为字符串
     * @throws FeatureNotImplementedException 当前仅保留业务入口
     */
    public void getSubmissionStatus(String submissionId) {
        throw new FeatureNotImplementedException();
    }

    /**
     * 校验提交归属及该次提交是否通过，再读取对应版本的复盘。
     *
     * @param submissionId 提交编号，按 API 契约保留为字符串
     * @throws FeatureNotImplementedException 当前仅保留业务入口
     */
    public void getReview(String submissionId) {
        throw new FeatureNotImplementedException();
    }
}
