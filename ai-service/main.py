"""Python AI 服务的入口。供 Java 后端调用，当前只登记内部路由。"""

from fastapi import FastAPI, HTTPException, status

app = FastAPI(title="Learn from Bug AI")
# 占位接口用 501 表示功能待实现。空候选是业务执行成功后的合法结果。
NOT_IMPLEMENTED = status.HTTP_501_NOT_IMPLEMENTED


@app.post("/internal/problem-candidates", status_code=NOT_IMPLEMENTED)
def generate_problem():
    """预留候选题接口。后续生成题面、代码、用例和复盘，由 Java 验题后发布。"""
    raise HTTPException(status_code=NOT_IMPLEMENTED, detail="NOT_IMPLEMENTED")


@app.post("/internal/counterexamples", status_code=NOT_IMPLEMENTED)
def find_counterexamples():
    """预留反例接口。后续向 Java 提供候选输入，由 Java 使用沙箱验证差异。"""
    raise HTTPException(status_code=NOT_IMPLEMENTED, detail="NOT_IMPLEMENTED")
