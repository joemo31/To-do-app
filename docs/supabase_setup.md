# Supabase Setup

## 1. Create Project

Create a Supabase project and copy:

- Project URL
- Anon public key

Use those values with:

```powershell
flutter run `
  --dart-define=SUPABASE_URL="https://YOUR_PROJECT_REF.supabase.co" `
  --dart-define=SUPABASE_ANON_KEY="YOUR_SUPABASE_ANON_KEY"
```

## 2. Enable Auth

In Supabase:

1. Go to Authentication.
2. Enable Email provider.
3. Decide whether email confirmation is required.
4. Add redirect URLs for mobile deep links later if email confirmation or password reset links are used.

Current app behavior:

- If Supabase defines are present, signup/login uses Supabase Auth.
- If defines are absent, the app uses local secure auth for development.

## 3. Apply Database Schema

Run:

`docs/database_schema.sql`

Then add RLS policies for each user-owned table. The schema file includes the policy pattern.

## 4. Required Before Cloud Sync

- Implement Supabase data repository for tasks/projects.
- Add migration from local starter data to cloud account.
- Add account deletion function.
- Add backup/export.
- Add attachment upload to Supabase Storage.

## 5. AI Edge Function

Recommended endpoint:

`https://YOUR_PROJECT_REF.functions.supabase.co/ai-plan`

Expected request:

```json
{
  "goal": "Learn a new language in 90 days",
  "locale": "en",
  "product": "life_os"
}
```

Expected response shape must match `AiGeneratedPlan` in:

`lib/models/productivity_models.dart`

Keep AI provider keys in the Edge Function environment, never in the mobile app.
