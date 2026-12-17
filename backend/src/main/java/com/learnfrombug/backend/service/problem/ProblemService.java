package com.learnfrombug.backend.service.problem;

import com.learnfrombug.backend.service.common.FeatureNotImplementedException;
import org.springframework.stereotype.Service;

/**
 * 题库服务。负责当前发布版本、历史版本访问范围和题面数据的组织。
 * 当前各入口只报告功能待实现，尚未查询数据库或改变应用状态。
 */
@Service
public class ProblemService {
    /**
     * 分页读取已发布题目。列表只使用各题的当前发布版本。
     *
     * @throws FeatureNotImplementedException 当前仅保留业务入口
     */
    public void listProblems() {
        throw new FeatureNotImplementedException();
    }

    /**
     * 查询当前发布版本并整理做题页数据。对外响应只包含公开样例。
     *
     * @param problemId 题目编号，按 API 契约保留为字符串
     * @throws FeatureNotImplementedException 当前仅保留业务入口
     */
    public void getProblem(String problemId) {
        throw new FeatureNotImplementedException();
    }

    /**
     * 校验版本所属题目。历史版本只允许账号读取自己提交过的版本。
     *
     * @param problemId 题目编号，按 API 契约保留为字符串
     * @param versionId 题目版本编号，按 API 契约保留为字符串
     * @throws FeatureNotImplementedException 当前仅保留业务入口
     */
    public void getProblemVersion(String problemId, String versionId) {
        throw new FeatureNotImplementedException();
    }
}
