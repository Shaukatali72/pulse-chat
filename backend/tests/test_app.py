from fastapi.testclient import TestClient
from backend.app import create_app


def test_message_roundtrip_and_isolation(tmp_path):
    client = TestClient(create_app(tmp_path / "chat.sqlite"))
    assert client.get("/rooms/studio/messages").json() == []
    assert client.post("/rooms/studio/messages", json={"author": "Alex", "text": "Hello!"}).status_code == 201
    assert client.get("/rooms/studio/messages").json()[0]["text"] == "Hello!"
    assert client.get("/rooms/design/messages").json() == []
    assert client.post("/rooms/studio/messages", json={"author": "Alex", "text": "   "}).status_code == 422
    restarted = TestClient(create_app(tmp_path / "chat.sqlite"))
    assert len(restarted.get("/rooms/studio/messages").json()) == 1


def test_suggestions_are_explicitly_rule_based(tmp_path):
    client = TestClient(create_app(tmp_path / "chat.sqlite"))
    response = client.post("/suggestions", json={"text": "Can we meet tomorrow?"})
    assert response.status_code == 200
    assert response.json()["mode"] == "rule_based"
    assert len(response.json()["replies"]) == 3
