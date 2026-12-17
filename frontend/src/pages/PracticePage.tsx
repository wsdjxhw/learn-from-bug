import { Link } from "react-router";
import { CodeEditor } from "../modules/editor/CodeEditor";

export function PracticePage() {
  return (
    <>
      <div className="page-heading">
        <h1>做题</h1>
        <Link to="/problems">返回题目列表</Link>
      </div>
      <div className="practice-grid">
        <section className="panel stack" aria-labelledby="ticket-heading">
          <h2 id="ticket-heading">工单</h2>
          <button className="button" type="button" disabled>查看提示</button>
        </section>

        <div className="stack practice-content">
          <section className="panel stack" aria-labelledby="editor-heading">
            <h2 id="editor-heading">代码编辑器</h2>
            <CodeEditor />
            <div className="actions">
              <button className="button" type="button" disabled>运行</button>
              <button className="button button-primary" type="button" disabled>提交</button>
            </div>
            <label className="field">
              根因说明（选填）
              <textarea rows={3} disabled />
            </label>
          </section>
          <section className="panel" aria-labelledby="cases-heading">
            <h2 id="cases-heading">公开样例</h2>
          </section>
          {/* 运行结果来自公开样例，判题结果来自提交。两个区域后续独立更新。 */}
          <section className="panel" aria-labelledby="run-heading">
            <h2 id="run-heading">运行结果</h2>
          </section>
          <section className="panel stack" aria-labelledby="judging-heading">
            <h2 id="judging-heading">判题结果</h2>
            <button className="button" type="button" disabled>查看复盘</button>
          </section>
        </div>
      </div>
    </>
  );
}
