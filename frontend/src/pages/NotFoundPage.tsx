import { Link } from "react-router";

export function NotFoundPage() {
  return (
    <div className="stack">
      <h1>页面不存在</h1>
      <Link to="/">返回首页</Link>
    </div>
  );
}
