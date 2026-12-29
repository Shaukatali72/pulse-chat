# PulseChat

A Flutter messaging portfolio project with a Python FastAPI backend, room-scoped SQLite messages and a clean lavender interface. This is a functional local-development MVP, not a secure production messenger.

## Actual Flutter screens

Rendered from the implemented widgets at a 390 × 844 logical-pixel viewport using fictional messages.

| Inbox | Conversation | Conversation summary |
| --- | --- | --- |
| <img src="docs/screenshots/inbox.png" width="230" alt="Inbox"/> | <img src="docs/screenshots/conversation.png" width="230" alt="Conversation"/> | <img src="docs/screenshots/summary.png" width="230" alt="Conversation summary"/> |

| Group info |
| --- |
| <img src="docs/screenshots/group-info.png" width="230" alt="Group info"/> |

## Implemented

- Three sample rooms, room navigation, message composer and manual refresh.
- API mode sends and lists messages, persists them by room, and polls every five seconds.
- Demo mode uses fictional in-memory messages. Fixed quick-reply chips populate the composer; a separate backend endpoint offers deterministic contextual suggestions.
- Recent message summary (extractive demo; optional OpenAI summarization with user consent) and recent participant information.
- Flutter Material 3, Cubit, repository interface and separate domain/data/presentation folders.
- Parameterized SQLite statements, input validation, timeouts and error states.

## Run locally

Flutter 3.47.8 / Dart 3.13.7; Python 3.13.

```bash
flutter pub get
flutter run
```

For the local backend:

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r backend/requirements.txt
uvicorn backend.app:production_app --factory --host 127.0.0.1 --port 8000
```

Android emulator development:
```bash
flutter run --dart-define=PULSE_API_URL=http://10.0.2.2:8000 --dart-define=PULSE_AUTHOR=Alex
```

A second client may use another sample author. API mode is unauthenticated: keep the backend local and use fictional messages only. No access control, encryption-at-rest, end-to-end encryption or production user identity is implemented. Device networking not verified; use HTTPS for other deployments.

## Structure and verification

`lib/features/chat/{domain,data,presentation}` holds models, repositories and Cubit; `lib/main.dart` contains app composition and screens; `backend/` contains the API and tests.

```bash
flutter analyze
flutter test
python -m pytest -q backend/tests
```

Optional screenshot test: `CAPTURE_SCREENSHOTS=1 FLUTTER_ROOT=/path/to/flutter flutter test test/screenshots_test.dart`.

## Design roadmap

![PulseChat concept board, not implemented screens](docs/design/concept.png)

Future work: authentication and authorization, WebSockets, pagination, message status, user settings, attachments, calls, production membership and native device tests. Quick replies remain rule-based/fixed; optional model summaries are not live-tested. Periodic polling is not WebSocket delivery.

## Hosted reviewer sandbox

Python service code stays in `backend/` in this repository; Flutter remains in `lib/`. See [deployment instructions](DEPLOYMENT.md) and the [Render Blueprint](render.yaml). The protected HTTPS gateway is deployed as a free Docker web service on Render. [Live health check](https://shaukatali-pulse-chat-api.onrender.com/health). Verified HTTP 200 for health and HTTP 401 for an unauthenticated application request on 29 December 2026. Live OpenAI calls and native-device connections have not been verified. Configure model/key only in server environment secrets. Free Render instances have ephemeral storage and cold starts.

**Verification scope:** Flutter static analysis, widget tests and deterministic screen captures; no claim of physical-device release certification or complete concept-board parity.
