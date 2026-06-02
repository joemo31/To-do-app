# Life OS

A premium bilingual productivity, habit, project planning, and AI-assisted life management app built with Flutter.

## What Is Built

- Arabic-first dashboard with RTL support
- English/Arabic language switching
- Daily tasks and habit tracking
- Streaks, calendar, and weekly analytics
- Sections for Health, Religious, Learning, Business, Family, Charity, Finance, and Personal Growth
- Arabic starter templates from the product brief
- Local login/signup flow with secure password hash storage
- Supabase Auth integration for production builds
- Project branches with progress tracking
- Edit and delete tasks, plans, projects, and AI-generated plans
- AI Coach that generates plans, schedules, habits, and resources
- Secure local AI key storage
- Local persistence through a repository abstraction
- Supabase/Postgres production schema draft

## Run

```powershell
flutter pub get
flutter run
```

For web preview:

```powershell
flutter run -d chrome
```

## Verify

```powershell
flutter analyze
flutter test
```

## AI Backend Hook

The app works offline with a local AI planning fallback. To connect a production backend, run with:

```powershell
flutter run --dart-define=AI_ASSISTANT_ENDPOINT=https://your-domain.com/ai/plan
```

The endpoint should return the same JSON shape as `AiGeneratedPlan`.

## Auth

The app uses Supabase Auth when production credentials are provided:

```powershell
flutter run `
  --dart-define=SUPABASE_URL="https://YOUR_PROJECT_REF.supabase.co" `
  --dart-define=SUPABASE_ANON_KEY="YOUR_SUPABASE_ANON_KEY"
```

If those values are absent, the app falls back to local secure auth for development.

## Android Play Store Build

Create the upload key once:

```powershell
./scripts/create_android_upload_keystore.ps1
```

Then build the Play Store app bundle:

```powershell
./scripts/build_android_playstore.ps1 `
  -SupabaseUrl "https://YOUR_PROJECT_REF.supabase.co" `
  -SupabaseAnonKey "YOUR_SUPABASE_ANON_KEY" `
  -BuildName "1.0.0" `
  -BuildNumber 1
```

Output:

`build/app/outputs/bundle/release/app-release.aab`

## iOS App Store Build

iOS release requires macOS and Xcode:

```bash
export SUPABASE_URL="https://YOUR_PROJECT_REF.supabase.co"
export SUPABASE_ANON_KEY="YOUR_SUPABASE_ANON_KEY"
BUILD_NAME=1.0.0 BUILD_NUMBER=1 ./scripts/build_ios_appstore.sh
```

## Documentation

- [Product plan](docs/product_plan.md)
- [Architecture](docs/architecture.md)
- [Production database schema](docs/database_schema.sql)
- [Supabase setup](docs/supabase_setup.md)
- [Store launch checklist](docs/store_launch_checklist.md)
- [Store listing draft](docs/store_listing.md)
- [Privacy policy draft](docs/privacy_policy.md)
- [Store privacy answers draft](docs/store_privacy_answers.md)
