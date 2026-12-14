# WAYSTONE MUSIC

A cross-platform, local-first music player and library with cloud synchronization planned.

**Platforms:** Web, Linux, Windows, macOS, Android and iOS (Flutter).
**Backend:** FastAPI + SQLite for development, PostgreSQL for production.

## Current MVP
- Spotify-inspired original dark interface
- Import local audio files
- Play, pause, seek and select tracks
- Search the imported library
- Downloads screen foundation
- Responsive layout for desktop and mobile

## Repository structure
- `app/` — Flutter client
- `backend/` — FastAPI service

## Run the Flutter app
Install Flutter stable and the platform prerequisites first.

```bash
cd app
flutter pub get
flutter run -d linux
```

For other targets, use `flutter devices` and choose an available device. Web can be run with `flutter run -d chrome`.

## Run the backend
Requires Python 3.11+.

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

Health check: http://127.0.0.1:8000/health

## Roadmap
1. Local playback and library MVP
2. Persistent local database and resilient download manager
3. Authorized provider adapters and licensing-aware downloads
4. Account authentication and cloud playlist/library sync
5. Background audio, mobile downloads and notifications
6. CI builds and signed platform releases

## Music rights
WAYSTONE MUSIC will only download or stream content when the source and license authorize it. It will not bypass DRM, paywalls, or provider restrictions. Provider availability depends on their APIs, terms, and licensing. Cloud sync initially targets metadata, playlists, favourites and listening history; audio uploads require explicit user action and appropriate rights.

## Status
Early development — not yet a production streaming service.