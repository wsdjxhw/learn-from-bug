export function ProblemListPage() {
  return (
    <>
      <h1>题目列表</h1>
      {/* 暂用空列表占位。接入题库后，根据请求结果显示加载中、空列表或失败状态。 */}
      <div className="panel empty-state">暂无题目</div>
    </>
  );
}
