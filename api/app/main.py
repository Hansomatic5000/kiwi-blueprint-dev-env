from fastapi import FastAPI

from .version import get_build_info

app = FastAPI()


@app.get("/status")
def status():
    return {"status": "ok"}


@app.get("/healthz")
def healthz():
    return {"status": "ok"}


@app.get("/readyz")
def readyz():
    return {"status": "ok"}


@app.get("/version")
def version():
    bi = get_build_info()
    return {"version": bi.version, "commit": bi.commit}
