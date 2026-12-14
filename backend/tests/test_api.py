from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "ok"


def test_playlist_lifecycle():
    created = client.post("/api/v1/playlists", json={"name": "Road trip", "track_ids": ["track-1"]})
    assert created.status_code == 201
    playlist_id = created.json()["id"]
    assert client.get("/api/v1/playlists").status_code == 200
    updated = client.put(f"/api/v1/playlists/{playlist_id}", json={"name": "Night drive"})
    assert updated.json()["name"] == "Night drive"
    assert client.delete(f"/api/v1/playlists/{playlist_id}").status_code == 204


def test_download_requires_permission():
    response = client.post("/api/v1/downloads/validate", json={
        "url": "https://example.com/song.mp3", "filename": "song.mp3"
    })
    assert response.status_code == 403
