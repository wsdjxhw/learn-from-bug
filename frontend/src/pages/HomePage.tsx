import { Link } from "react-router";

export function HomePage() {
  return (
    <div className="home">
      <h1>Bug 练习</h1>
      <div className="actions">
        <Link className="button button-primary" to="/problems">开始练习</Link>
        <Link className="button" to="/me/progress">练习记录</Link>
      </div>
    </div>
  );
}
