package com.learnfrombug.backend.service.progress;

import com.learnfrombug.backend.service.common.FeatureNotImplementedException;
import org.springframework.stereotype.Service;

/**
 * 练习记录服务。按当前账号范围查询记录，并按后端设计组织分页和完成状态。
 * 当前各入口只报告功能待实现，尚未查询数据库或改变应用状态。
 */
@Service
public class ProgressService {
    /**
     * 按账号和题目汇总完成状态，按最近提交时间和题目编号分页。
     *
     * @throws FeatureNotImplementedException 当前仅保留业务入口
     */
    public void listProgress() {
        throw new FeatureNotImplementedException();
    }

    /**
     * 限定账号和题目范围，按提交时间和提交编号分页。
     *
     * @param problemId 题目编号，按 API 契约保留为字符串
     * @throws FeatureNotImplementedException 当前仅保留业务入口
     */
    public void listProblemSubmissions(String problemId) {
        throw new FeatureNotImplementedException();
    }
}
