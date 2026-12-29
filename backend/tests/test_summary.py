from fastapi.testclient import TestClient
from backend import app as service


def test_summary_local_and_ai(tmp_path, monkeypatch):
    client = TestClient(service.create_app(tmp_path / "chat.sqlite"))
    client.post("/rooms/studio/messages", json={"author": "Alex", "text": "Review sprint"})
    local = client.post("/rooms/studio/summary", json={"use_ai": False})
    assert local.json()["mode"] == "extractive"
    assert local.json()["highlights"] == ["Alex: Review sprint"]
    monkeypatch.setattr(service.ai, "configured", lambda: True)
    monkeypatch.setattr(service.ai, "json_completion", lambda *_: {"highlights": ["Review sprint"], "actions": ["Review sprint notes"]})
    live = client.post("/rooms/studio/summary", json={"use_ai": True})
    assert live.status_code == 200
    assert live.json()["mode"] == "live"
    assert live.json()["actions"] == ["Review sprint notes"]
