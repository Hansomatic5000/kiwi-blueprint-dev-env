from fastapi import FastAPI

app = FastAPI(title="Human ID API")


@app.get("/status")
def status() -> dict:
    return {"status": "ok"}
