# Élan — The Duolingo of daily reading

> Mobile app (iOS + Android) that enforces a daily reading habit through randomized notifications, timed sessions, and AI-generated comprehension questions.
>
> Application mobile (iOS + Android) qui impose une discipline de lecture quotidienne via notifications aléatoires, contrainte temporelle, et questions de compréhension générées par IA.

## 🧰 Stack

- **Framework** — Flutter · Dart 3.9
- **State management** — Riverpod 2.x
- **Navigation** — GoRouter 14
- **Backend** — Firebase (Auth, Firestore, Cloud Messaging, Cloud Functions)
- **AI** — Anthropic Claude API (question generation via Cloud Functions)
- **Payments** — RevenueCat (freemium subscriptions)
- **Auth** — Google Sign-In + Sign in with Apple

## ✨ Features

### Core loop
- Random notification within the user's chosen time window
- 30-minute grace period to start
- Timed reading of a segment
- 3 multiple-choice comprehension questions
- Streak validated only if 3/3 correct

### Streak & gamification
- Daily streak counter with badges (10, 50, 100 days)
- Lost if skipped or if < 3/3 correct
- Free tier capped at streak 3; premium unlimited

### Freemium (RevenueCat)
- **Free** — 10 min sessions, random excerpts, pre-generated questions, no history
- **Premium** — custom duration, book choice, narrative continuity, AI-generated questions, full history

### Notification scheduling
- Cloud Function cron picks a random time in the user's window each night
- Per-minute Cloud Function sends due notifications
- Session timeout triggers streak failure

## 🏗 Architecture

Clean Architecture with feature-based folders:

- `lib/core/` — theme, constants, routing, utils, extensions
- `lib/data/` — Firestore models, datasources, repository implementations
- `lib/domain/` — entities, repository interfaces, use cases
- `lib/presentation/` — screens, widgets, Riverpod providers (per feature)
- `functions/` — Firebase Cloud Functions (TypeScript) — notification cron, AI question generation
- `scripts/` — admin scripts for pre-generating content (free tier fallback questions)

See [`ARCHITECTURE.md`](./ARCHITECTURE.md) for the full product spec and data model.

## 🚀 Run locally

```bash
flutter pub get
flutterfire configure      # or restore lib/firebase_options.dart from your backup
flutter run
```

### Cloud Functions (backend)

```bash
cd functions
npm install
cp .env.example .env
# Fill ANTHROPIC_API_KEY (from https://console.anthropic.com/)
npm run serve               # or deploy: firebase deploy --only functions
```

## 📸 Screenshots

*To be added.*

## 👤 Author

**Augustin Drye** — Freelance full-stack developer
Mobile (Flutter) · Web (TypeScript / Node.js) · Paris, France

[augustin.drye@gmail.com](mailto:augustin.drye@gmail.com) · [LinkedIn](https://www.linkedin.com/in/augustin-drye-845a8a20b/) · [Malt](https://www.malt.fr/profile/augustindrye)

## 📄 License

MIT — see [`LICENSE`](./LICENSE).
