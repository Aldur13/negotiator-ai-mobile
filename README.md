# Negotiator AI — Mobile

Flutter/Android port of [Negotiator AI](https://github.com/Aldur13) — Negotiation & Debate Assistant. Talks to the existing FastAPI backend over HTTP/WebSocket; no AI logic is reimplemented in Dart.

## Features

- Dashboard with score history, favorite strategies, recent scenarios/sessions
- Scenario builder + AI analysis (BATNA ladder, success/difficulty/risk), scored arguments, counterargument trees, ranked strategies
- Debate mode: for/against arguments with effectiveness scores, weak points, fallacies, evidence, rebuttals
- Practice mode: chat against a 6-personality AI opponent with token-streamed replies
- Live coaching mode: log a real negotiation as it happens for real-time suggestions
- Live coach panel: negotiation memory, opponent-style inference, BATNA alerts
- Performance reports (radar chart) and a "What if?" branching simulator

## Stack

Flutter, `flutter_riverpod`, `go_router`, `dio`, `web_socket_channel`, `fl_chart`, `shared_preferences`.

## Running

The backend (a separate FastAPI project) must be reachable from the device:

```bash
# from the backend's directory
python -m uvicorn app.main:app --host 0.0.0.0 --port 8010 --reload
```

Then, from `app/`:

```bash
flutter pub get
flutter run
```

On first launch, enter the backend URL (`http://10.0.2.2:8010` on the Android emulator, or your machine's LAN IP on a physical device).
