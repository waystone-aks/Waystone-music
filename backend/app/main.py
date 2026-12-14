from datetime import datetime, timezone
from uuid import uuid4

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

app = FastAPI(title="WAYSTONE MUSIC API", version="0.1.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Restrict to deployed client origins before production.
    allow_credentials=False,
    allow_methods=["GET", "POST", "PUT", "DELETE"],
    allow_headers=["*"],
)

playlists: dict[str, dict] = {}


class PlaylistCreate(BaseModel):
    name: str = Field(min_length=1, max_length=100)
    track_ids: list[str] = Field(default_factory=list, max_length=1000)


class PlaylistUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=100)
    track_ids: list[str] | None = Field(default=None, max_length=1000)


class DownloadRequest(BaseModel):
    url: str = Field(min_length=8, max_length=2048)
    filename: str = Field(min_length=1, max_length=255)
    source_authorized: bool = False


@app.get("/")
def root():
    return {"name": "WAYSTONE MUSIC API", "status": "running", "version": "0.1.0"}


@app.get("/health")
def health():
    return {"status": "ok", "timestamp": datetime.now(timezone.utc).isoformat()}


@app.get("/api/v1/playlists")
def list_playlists():
    return list(playlists.values())


@app.post("/api/v1/playlists", status_code=201)
def create_playlist(payload: PlaylistCreate):
    playlist_id = str(uuid4())
    playlist = {
        "id": playlist_id,
        "name": payload.name,
        "track_ids": payload.track_ids,
        "updated_at": datetime.now(timezone.utc).isoformat(),
    }
    playlists[playlist_id] = playlist
    return playlist


@app.put("/api/v1/playlists/{playlist_id}")
def update_playlist(playlist_id: str, payload: PlaylistUpdate):
    playlist = playlists.get(playlist_id)
    if playlist is None:
        raise HTTPException(status_code=404, detail="Playlist not found")
    playlist.update(payload.model_dump(exclude_unset=True))
    playlist["updated_at"] = datetime.now(timezone.utc).isoformat()
    return playlist


@app.delete("/api/v1/playlists/{playlist_id}", status_code=204)
def delete_playlist(playlist_id: str):
    if playlists.pop(playlist_id, None) is None:
        raise HTTPException(status_code=404, detail="Playlist not found")


@app.post("/api/v1/downloads/validate")
def validate_download(payload: DownloadRequest):
    if not payload.source_authorized:
        raise HTTPException(
            status_code=403,
            detail="Confirm that you own the content or have permission to download it.",
        )
    return {"accepted": True, "filename": payload.filename,
            "message": "Authorized request accepted for client-side download handling."}
