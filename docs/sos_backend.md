# SOS backend: what the server must do

Written for the KinSign AI team member who builds the backend (Flask or
Firebase Cloud Functions).

The app never pushes to other phones and never sends SMS. It saves the alert
to Firestore and asks the server to alert the guardians. Until the server
exists, the app uses mocks (`lib/features/sos/data/mock_*.dart`).

## Firestore

`alerts/{alertId}`, created by the app:

| Field | Type | Written by |
|---|---|---|
| `userId` | string | app |
| `time` | timestamp | app (server timestamp) |
| `lat`, `lng` | number or null | app, every 15 s while active |
| `accuracy`, `locationUpdatedAt` | number, timestamp | app |
| `status` | `sending` / `sent` / `failed` / `resolved` | app |
| `acknowledgedBy` | array of guardian uids | guardian app ("I'm on my way") |
| `deliveries` | array of `{guardianUid, name, phone, state}` | server |

`state` is one of: `pending`, `push`, `seen`, `onTheWay`, `sms`, `failed`.

Security rules: only the owner may create the alert and change `status` and
the location. Only that user's guardians may read it and add themselves to
`acknowledgedBy`. Only the server (Admin SDK) writes `deliveries`.

## Endpoints (Flask)

`POST /api/sos/alerts/<alertId>/notify`
- Header: `Authorization: Bearer <Firebase ID token>`. Check that the token's
  uid owns the alert.
- Body: `{"alertId": "...", "push": true}`
- For each guardian: send an FCM message to their device tokens, with high
  priority and a notification channel the guardian app sets up. Set their
  delivery `state` to `push` when FCM accepts the message, and to `seen` when
  the guardian app opens it.
- After 10 seconds, send an SMS through the gateway (Twilio or a local
  provider) to every guardian still at `pending`, then set `state` to `sms`
  (or to `failed`). When `push` is false, send the SMS straight away.
- Reply `200` as soon as the job is queued. Don't wait for the SMS.

`POST /api/devices`, body `{"userId": "...", "token": "<FCM token>"}`
- Stores the guardian phone's push token in `users/{uid}/devices`.

## Server secrets

Keep these in the server's own `.env`, never in the app or in git:
`GOOGLE_APPLICATION_CREDENTIALS` (path to the Firebase service-account JSON),
`TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`, `TWILIO_FROM_NUMBER`.
