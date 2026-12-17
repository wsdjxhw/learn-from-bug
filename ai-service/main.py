from fastapi import FastAPI, HTTPException, status

app = FastAPI(title="Learn from Bug AI")
NOT_IMPLEMENTED = status.HTTP_501_NOT_IMPLEMENTED


@app.post("/internal/problem-candidates", status_code=NOT_IMPLEMENTED)
def generate_problem():
    raise HTTPException(status_code=NOT_IMPLEMENTED, detail="NOT_IMPLEMENTED")


@app.post("/internal/counterexamples", status_code=NOT_IMPLEMENTED)
def find_counterexamples():
    raise HTTPException(status_code=NOT_IMPLEMENTED, detail="NOT_IMPLEMENTED")
