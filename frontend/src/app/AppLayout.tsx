import { Link, Outlet } from "react-router";

export function AppLayout() {
  return (
    <>
      <header className="site-header">
        <div className="container">
          <Link className="site-title" to="/">Bug 练习</Link>
        </div>
      </header>
      <main className="container page">
        <Outlet />
      </main>
    </>
  );
}
