# Grounded Wiki iOS

SwiftUI iOS companion app for [Grounded Wiki](https://github.com/bmerza/grounded-wiki).

Grounded Wiki answers with **verbatim Wikipedia excerpts** and citations. It does not generate answer text.

## Status

- **Server mode: working.** Connects to a running Grounded Wiki backend (`/api/health`, `/api/ask`) and renders grounded answers with citations.
- **On-device mode: available via pay only.** The app includes the on-device mode/settings flow (local ZIM selection), but full local ZIM querying/rendering requires a native Kiwix/libzim iOS integration that is available via pay only. This public build reports that capability explicitly.

## Features

- Server mode (working): ask questions against a running Grounded Wiki server.
- On-device mode UI: select a local `.zim` file and switch modes (local query available via pay only).
- Chat UI with sample questions, loading/error/refusal states.
- Verbatim answer units with citations and source links.
- In-app source reader (`WKWebView`, JavaScript disabled) for server citations.
- Saved chats (save/load/delete) stored locally on device.
- Settings (base URL, on-device mode, ZIM file/path selection).
- About screen.

## Screenshot

![Grounded Wiki iOS chat screen](docs/screenshots/chat-empty.png)

## Project

- Xcode project: `GroundedWikiIOS.xcodeproj`
- Scheme: `GroundedWikiIOS`
- Target: iOS 16+ (iPhone/iPad)
- Stack: SwiftUI + URLSession + WebKit

## Build

Open `ios/GroundedWikiIOS.xcodeproj` in Xcode and run the `GroundedWikiIOS` scheme, or build from terminal:

```bash
xcodebuild -project GroundedWikiIOS.xcodeproj \
  -scheme GroundedWikiIOS \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

## Run with a local backend

1. Start the Grounded Wiki backend (from repo root):

   ```bash
   uv run grounded-wiki --zim data/zim/<archive>.zim --host 127.0.0.1 --port 8080
   ```

2. In the iOS app Settings, set Base URL:
   - iOS Simulator: `http://127.0.0.1:8080`
   - Physical device: `http://<your-computer-lan-ip>:8080`

## Architecture

See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## License

Grounded Wiki iOS — Copyright (c) 2026 Bogdan Merza.

Licensed under **GPL-3.0-or-later**. See [`LICENSE`](LICENSE).
