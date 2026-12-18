# iOS Architecture (GroundedWikiIOS)

This iOS companion app connects to the same Grounded Wiki backend/API contract used by [Grounded Wiki](https://github.com/bmerza/grounded-wiki).

## Components

```mermaid
flowchart TB
    subgraph IOS[GroundedWikiIOS SwiftUI app]
        App[GroundedWikiIOSApp]
        Root[RootView + screens]
        VM[ChatViewModel]
        Settings[AppSettings / UserDefaults]
        Store[ChatStore / saved_chats.json]
        API[GroundedWikiAPI URLSession]
        ZIM[OnDeviceZimEngine]
        Reader[WKWebView reader]
    end

    subgraph Backend[Grounded Wiki server]
        Ask[/POST /api/ask/]
        Health[/GET /api/health/]
        Article[/GET /article/.../]
    end

    subgraph Local[Local device]
        ZIMFile[(Selected .zim file path)]
        Saved[(Saved chats JSON)]
    end

    App --> Root
    Root --> VM
    VM --> Settings
    VM --> Store
    VM --> API
    VM --> ZIM
    API --> Ask
    API --> Health
    Root --> Reader
    Reader --> Article
    ZIM --> ZIMFile
    Store --> Saved
```

## Mode behavior

- **Server mode (working):** fully supported. The app calls the running Grounded Wiki backend (`/api/health`, `/api/ask`) and opens cited article pages in the in-app reader.
- **On-device mode (available via pay only):** UI/settings flow is present (select local ZIM, mode toggle, status). Full local ZIM querying/rendering requires a native Kiwix/libzim iOS integration/distribution that is available via pay only; this public build does not bundle that paid native component and therefore reports the capability explicitly instead of returning fake grounded results.

## Data flow

```mermaid
sequenceDiagram
    participant U as User
    participant UI as iOS UI
    participant VM as ChatViewModel
    participant API as GroundedWikiAPI
    participant S as Grounded Wiki server

    U->>UI: Enter question
    UI->>VM: sendQuestion()
    VM->>API: POST /api/ask
    API->>S: JSON request
    S-->>API: AskResponse (units/refusal + citations)
    API-->>VM: Decoded response
    VM-->>UI: Render verbatim units + citation
    U->>UI: Open citation
    UI->>S: /article/... in WKWebView
```

## Notes

- Answer text is never generated on-device by an LLM; server responses are rendered as returned (verbatim cited units or explicit refusal).
- Saved chats and settings are stored locally on device.
- Reader disables JavaScript in `WKWebView`.
