# KinSign AI

KinSign AI is an Android app that helps Deaf and hard-of-hearing people in Pakistan communicate with hearing people, and helps anyone learn **Pakistan Sign Language (PSL)**. It translates signs to text and speech using on-device machine learning, turns speech and text into captions and sign clips, offers structured PSL lessons and quizzes, and includes safety features such as SOS alerts to emergency contacts and guardians.

This is a Final Year Project (FYP).

## Team

| Name | Role |
| --- | --- |
| Muhammad Usman | Team member |
| Faiqa Rauf | Team member |
| Misbah Hamid | Team member |
| Aiman Hassan | Team member |
| Bilal Arif | Advisor |

## Tech stack

- **Flutter** (Dart): Android app
- **Firebase**: authentication, Firestore, storage, cloud messaging (to be added)
- **Flask backend**: REST API in a **separate repository**
- **MediaPipe + TensorFlow Lite**: on-device hand/pose landmark detection and sign classification
- **go_router**: navigation
- **flutter_riverpod**: state management and dependency injection

## Folder structure

The app uses a **feature-first, clean-architecture** layout. Each feature owns its own code, split into three layers.

```
kinsign_ai/
├── .github/
│   ├── workflows/ci.yml          # analyze + test on every push/PR to main and development
│   └── pull_request_template.md
├── android/                      # native Android project (MediaPipe bridge if needed)
├── assets/
│   ├── images/  icons/
│   ├── sign_clips/               # sign videos for text-to-sign and the dictionary
│   ├── lessons/                  # lesson videos and captions
│   └── models/                   # TFLite model(s) + labels.txt
├── docs/                         # SRS, design, test cases, release notes
├── test/                         # unit and widget tests
└── lib/
    ├── main.dart                 # entry point (Firebase init goes here)
    ├── app.dart                  # MaterialApp.router, theme, router
    ├── core/
    │   ├── constants/            # app-wide constants
    │   ├── theme/                # colours, text styles, ThemeData
    │   ├── errors/               # failures and exceptions
    │   ├── router/               # go_router routes
    │   └── utils/                # validators (email, phone, password), helpers
    ├── shared/
    │   ├── widgets/              # reusable buttons, fields, loaders, large-caption text
    │   └── services/             # notifications, location, permissions, TTS
    └── features/
        ├── auth/                 # sign-up, login, logout, reset password, account deletion
        ├── onboarding/           # first-launch tour
        ├── home/                 # role-based home: Deaf user, hearing user, guardian
        ├── profile_settings/     # profile, language, voice, caption size, privacy and consent
        ├── contacts/             # emergency contacts, guardian linking by code
        ├── sos/                  # SOS button, live location, SMS fallback, alert history, medical ID
        ├── communication/
        │   ├── sign_to_text/     # camera, landmarks, TFLite prediction, confidence
        │   ├── speech_to_text/   # live captions (Urdu and English)
        │   ├── text_to_sign/     # words to sign clips, replay and slow motion
        │   ├── face_to_face/     # combined two-person screen
        │   ├── quick_phrases/    # one-tap phrases, hospital/shop/bank packs
        │   ├── history/          # conversation history
        │   └── video_call/       # FYP-II
        ├── learning/             # lessons, quizzes, exams, progress, badges, dictionary
        ├── reminders/            # medicine, school, appointments; vibration and flash alerts
        ├── interview_practice/   # mock interviews and feedback (FYP-II)
        └── admin/                # courses, quizzes, sign clips, users, analytics
```

Every feature folder (including each `communication/` sub-feature) contains:

| Layer | Contents |
| --- | --- |
| `data/` | models (JSON/Firestore mapping), data sources (Firestore, Flask API, TFLite), repository implementations |
| `domain/` | entities, repository interfaces, business rules / use cases; plain Dart with no Flutter or Firebase imports |
| `presentation/` | screens, widgets, Riverpod providers/controllers |

Dependencies point inward: `presentation → domain ← data`. Features should not import each other's `data/` layers; share code through `core/` or `shared/`.

Empty folders contain a `.gitkeep` file so Git tracks them. Delete it once the folder has real files.

## Setup

**Prerequisites:** Flutter SDK (stable channel), Android Studio with the Android SDK, an Android device or emulator, Git.

```powershell
git clone <repo-url>
cd kinsign_ai
flutter pub get
flutter analyze
flutter test
flutter run
```

Firebase is not configured yet. When it is, each developer must place their own `android/app/google-services.json` (it is git-ignored and must never be committed). The same applies to `.env`, keystores (`*.jks`) and `key.properties`.

## Git workflow

- **`main`** is protected. It holds release-ready code only and is updated by PR from `development`.
- **`development`** is the integration branch. All feature work branches off it and merges back into it.
- **Feature branches** are named after the Jira ticket: `feature/KS-xx-short-name`, e.g. `feature/KS-41-onboarding-tour`. Use `fix/KS-xx-short-name` for bug fixes.
- **Pull requests**: open a PR into `development`, fill in the PR template, and get **at least one review** from a teammate before merging. CI (analyze + test) must pass.
- **Commit messages** start with a prefix:
  - `feat:` new feature
  - `fix:` bug fix
  - `docs:` documentation only
  - `test:` adding or updating tests
  - `chore:` tooling, config, dependencies, refactors with no behaviour change

  Example: `feat: add emergency contact form (KS-52)`

Typical flow:

```powershell
git checkout development
git pull
git checkout -b feature/KS-41-onboarding-tour
# ...work, commit...
git push -u origin feature/KS-41-onboarding-tour
# open a PR into development on GitHub
```
