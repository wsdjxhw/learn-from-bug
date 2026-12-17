import { Link } from "react-router";

export function ProgressPage() {
  return (
    <>
      <div className="page-heading">
        <h1>练习记录</h1>
        <button className="button" type="button" disabled>退出登录</button>
      </div>
      {/* 接入接口后先加载题目摘要，展开某一题时再请求该题的提交历史。 */}
      <div className="panel empty-state">
        <p>暂无练习记录</p>
        <Link to="/problems">开始练习</Link>
      </div>
    </>
  );
}
