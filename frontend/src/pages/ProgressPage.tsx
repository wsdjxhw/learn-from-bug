import { Link } from "react-router";

export function ProgressPage() {
  return (
    <>
      <div className="page-heading">
        <h1>练习记录</h1>
        <button className="button" type="button" disabled>退出登录</button>
      </div>
      <div className="panel empty-state">
        <p>暂无练习记录</p>
        <Link to="/problems">开始练习</Link>
      </div>
    </>
  );
}
