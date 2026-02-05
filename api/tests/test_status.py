from fastapi.testclient import TestClient

from app.main import app


def test_status_ok() -> None:
    client = TestClient(app)
    response = client.get("/status")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}
