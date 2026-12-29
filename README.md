# PulseChat

A Flutter messaging portfolio project with a Python FastAPI backend, room-scoped SQLite messages and a clean lavender interface. This is a functional local-development MVP, not a secure production messenger.

## Actual Flutter screens

Rendered from the implemented widgets at a 390 × 844 logical-pixel viewport using fictional messages.

| Inbox | Conversation |
| --- | --- |
| <img src="docs/screenshots/inbox.png" width="310" alt="PulseChat room list"> | <img src="docs/screenshots/conversation.png" width="310" alt="Chat with quick replies and composer"> |

## Implemented

- Three sample rooms, room navigation, message composer and manual refresh.
- API mode sends and lists messages, persists them by room, and polls every five seconds.
- Demo mode uses fictional in-memory messages. Fixed quick-reply chips populate the composer; a separate backend endpoint offers deterministic contextual suggestions.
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

Future work: authentication and authorization, WebSockets, pagination, message status, live model suggestions with consent, user settings, attachments and native device tests. Current suggestions are rule-based/fixed, not live AI; periodic polling is not WebSocket delivery.
