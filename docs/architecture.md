# Life OS Architecture

## Recommended Stack

### Mobile

- Flutter and Dart for one high-quality Android/iOS codebase
- Riverpod for predictable state management
- GoRouter for scalable navigation
- Material 3 with custom theme tokens
- `flutter_localizations` for Arabic/English and future languages
- `flutter_secure_storage` for secrets and sensitive local values
- Local auth adapter for the current offline build

### Local Data

Current implementation:

- Repository abstraction in `lib/repositories`
- JSON snapshot persistence through `SharedPreferencesAppRepository`
- This keeps the first build fast, testable, and portable across web preview and mobile

Production migration:

- Drift SQLite for relational local-first data
- Background sync queue for offline writes
- Encrypted backup exports

### Cloud

Recommended production backend:

- Supabase Auth
- Supabase Postgres
- Supabase Storage for attachments
- Row Level Security on every user-owned table
- Edge Functions for AI planning and online search

### AI and Search

The mobile app should never expose provider secrets. Use this flow:

1. App sends a goal/task to the backend endpoint.
2. Backend authenticates the user.
3. Backend calls the AI provider.
4. Backend calls a search provider for web, YouTube, courses, books, and tutorials.
5. Backend stores useful AI resources in Postgres.
6. App receives a normalized `AiGeneratedPlan`.

The Flutter app already supports:

- Local fallback planning
- Optional `AI_ASSISTANT_ENDPOINT`
- Secure key storage
- Adding AI plans into the planner

## Clean Architecture

```mermaid
flowchart TD
  UI["Flutter Screens"]
  State["Riverpod AppController"]
  Domain["Models and Business Rules"]
  Repo["Repository Interfaces"]
  Local["Local Storage"]
  Secure["Secure Storage"]
  AI["AI Assistant Service"]
  Cloud["Future Supabase API"]

  UI --> State
  State --> Domain
  State --> Repo
  Repo --> Local
  State --> Secure
  State --> AI
  AI --> Cloud
```

## Code Structure

- `lib/app`: app shell and routing
- `lib/core`: localization, theme, utilities
- `lib/models`: domain models
- `lib/repositories`: persistence, secure settings, AI service
- `lib/features/dashboard`: daily command center
- `lib/features/planner`: tasks, habits, sections, plans
- `lib/features/ai`: AI planning and resources
- `lib/features/settings`: language, security, backup-ready settings
- `lib/features/templates`: starter Arabic content

## Security Decisions

- Current login/signup is local-only and stores account data plus a password hash in secure storage.
- Production login should move to Supabase Auth before cloud sync is enabled.
- AI key is stored with platform secure storage.
- The app is designed for server-side AI calls in production.
- User content is modeled as user-owned records for future Row Level Security.
- Attachments should move to Supabase Storage with signed URLs.
- Backups should be encrypted before export.
- Never ship AI/search provider keys in the mobile binary.

## Notification Design

Use `flutter_local_notifications` in the next implementation pass:

- Morning review reminder
- Bedtime review reminder
- Task due reminders
- Recurring habit reminders
- Smart reminders based on missed streaks

Notification rules should be stored locally first and synced later.

## Internationalization

Arabic is the default locale in the starter app. The app supports:

- Arabic
- English
- RTL layout
- Future language additions through `AppLocalizations`

Production should migrate string maps to ARB files once translator workflows begin.
