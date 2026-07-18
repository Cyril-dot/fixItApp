# FixIt — Ghanaian Local Labor Marketplace (Flutter)

Safe local work. Verified workers. Protected payments. Trusted jobs. 🇬🇭

A full frontend-only Flutter application implementing the FixIt platform vision:
escrow-protected hiring, verified workers, evidence-based disputes, protected chat,
and an AI assistant powered by NVIDIA — with a Ghanaian kente/adinkra visual identity
in both light and dark mode.

## What's inside

| Area | Details |
|---|---|
| Splash + onboarding | Animated kente splash, 4-slide trust walkthrough |
| Auth | Login / registration with full validation (Ghana phone format, email, password rules), simulated email+phone OTP, client/worker role selection |
| Worker verification | Simulated live Ghana Card scan + face match flow (Level 2 verification) |
| Client side | Dashboard, post job (with validation), emergency jobs with 5% surcharge, escrow funding sheet (MoMo / card), worker directory, my jobs, payment release, reviews |
| Worker side | Dashboard with stats, browse/filter open jobs, accept → start → evidence → complete state machine, wallet with payouts |
| Escrow | Full state machine (funded → held → released / disputed / refunded), 10% platform fee shown transparently |
| Chat | Unlocked only post-escrow, AI-style rule enforcement (blocks phone numbers, emails, off-platform payment asks), privacy notice |
| Disputes | Dispute form with validation, 4-level escalation tracker (AI review → moderator → senior officer → external arbitration) |
| AI assistant | Direct calls to NVIDIA NIM (`minimaxai/minimax-m3`) — paste your API key in Profile → Settings |
| Theming | Light + dark mode, kente strip signature on every screen edge, adinkra watermarks, Unbounded + Sora typography |
| Storage | All data persists locally via `shared_preferences`; the persistence layer is isolated in `lib/services/app_state.dart` so it can be swapped for a Neon/Postgres API later without touching UI |

## New in this build

- **Public home page** — visitors browse verified workers, ratings, reviews and a feed of recently completed jobs before signing in; booking prompts sign-in
- **Worker public profiles** — photo, badges, work gallery, video tiles, client reviews, recently completed jobs, one-tap booking (prefills the job category)
- **Category + text search** on the home page
- **Futuristic FixIt logo** + 10-second animated boot splash with progress
- **Live clock** on the home page and both dashboards
- **Arkesel SMS OTP** — real 6-digit SMS codes at sign-up (set your key in `lib/config.dart`; demo mode accepts any 6 digits when unset)
- **Ghana Card verification** — upload a card photo + card number (GHA-XXXXXXXXX-X), name and DOB validation
- **Profile photos & work galleries** — upload from your device (image_picker)
- **Flyer & QR studio** — after sign-up, drag-and-drop your personal flyer, pick a style, scan the QR to your profile, and download as PNG
- **Reviews that count** — releasing payment publishes a review that updates the worker's average rating, and auto-posts the completed job to the public feed
- Fonts changed to **Space Grotesk + Manrope**; selected buttons/chips/nav now use solid gold with dark ink for strong contrast

## Keys (lib/config.dart)

```dart
const kDefaultNvidiaApiKey = 'nvapi-...';   // AI assistant
const kArkeselApiKey = '...';               // real SMS OTP (sms.arkesel.com)
const kArkeselSenderId = 'FixIt';           // your approved sender ID
```

## Run it

```bash
flutter pub get
flutter run
```

Demo worker login: `kwame@fixit.gh` (any password). Or create a fresh client/worker account.

## Enable the AI assistant

1. Get a key at build.nvidia.com (starts with `nvapi-`).
2. In the app: Profile → Settings → NVIDIA API key → paste → Save.
3. The Assistant tab now answers with the MiniMax M3 model.

The key is stored only on the device (shared_preferences) and sent only to
`https://integrate.api.nvidia.com`. Note: shipping a personal API key inside a
production app is not safe — when you go live, proxy this call through a small
backend so the key stays server-side.

## Project structure

```
lib/
├── main.dart                  # entry, theming, provider wiring
├── theme/app_theme.dart       # palette + light/dark themes
├── widgets/kente.dart         # KenteStrip, AdinkraMark, KenteScaffold, StatusPill
├── models/models.dart         # User, Job, ChatMessage, Dispute + JSON
├── services/
│   ├── app_state.dart         # all state + local persistence + seed data
│   └── ai_service.dart        # NVIDIA chat completions client
└── screens/                   # splash, onboarding, auth, verification,
                               # dashboards, jobs, post job + escrow, chat,
                               # disputes, AI assistant, wallet, profile
```

## Swapping local storage for Neon later

Every read/write goes through `AppState`. Replace the `_persist()` /
`init()` bodies (and the mutation methods) with HTTP calls to your future
backend and the entire UI keeps working unchanged.
