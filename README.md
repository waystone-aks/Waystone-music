# WAYSTONE MUSIC v1.0

A lightweight music player for Android, Linux and desktop browsers.

## Features
- Import local audio files (MP3, WAV, M4A and browser-supported formats)
- Local library stored in browser storage
- Search and favorites
- Play, pause, previous, next, seek and volume
- Shuffle and repeat
- Installable PWA with an offline app shell

## Android
After GitHub Pages is enabled, open the Pages website in Chrome. Tap **⋮ > Install app** or **Add to Home screen**.

## Linux
Open the Pages website in Chrome and choose **Install app** from the browser menu. Alternatively, download the repository ZIP, extract it, open a terminal in the folder and run:

```bash
python3 -m http.server 8000
```

Then visit `http://localhost:8000`.

## Important
This release plays audio files you import. It does not include a licensed online streaming catalogue or an AI music-generation backend. Imported tracks are stored in this browser's local site storage; clearing browser site data may remove them. Keep original audio files backed up.

This is an installable web app (PWA), not a signed native Android APK.
