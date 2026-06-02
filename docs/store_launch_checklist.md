# Life OS Store Launch Checklist

Current date checked: 2026-06-02.

## Accounts Needed

- Google Play Console developer account
- Apple Developer Program account
- Supabase project
- Public website or hosted page for privacy policy
- Support email inbox

## Current Technical Status

- Android app ID: `com.lifeos.lifeos`
- iOS bundle ID placeholder: set in Xcode before App Store upload
- Android target SDK: 35
- Supabase Auth is wired when `SUPABASE_URL` and `SUPABASE_ANON_KEY` are provided
- Local auth remains only as a development fallback
- Play Store app bundle builds successfully

## Android Release

1. Create upload keystore:

   ```powershell
   ./scripts/create_android_upload_keystore.ps1
   ```

2. Edit `android/key.properties` and replace the template passwords.

3. Create a Supabase project and copy the project URL and anon key.

4. Build the Play Store bundle:

   ```powershell
   ./scripts/build_android_playstore.ps1 `
     -SupabaseUrl "https://YOUR_PROJECT_REF.supabase.co" `
     -SupabaseAnonKey "YOUR_SUPABASE_ANON_KEY" `
     -BuildName "1.0.0" `
     -BuildNumber 1
   ```

5. Upload:

   `build/app/outputs/bundle/release/app-release.aab`

6. Complete Play Console sections:

   - App access
   - Data safety
   - Content rating
   - Target audience
   - Privacy policy URL
   - Store listing
   - Screenshots
   - Production release notes

## iOS Release

iOS release must be completed on macOS with Xcode.

1. Open `ios/Runner.xcworkspace`.
2. Set Team, Bundle Identifier, signing, and capabilities.
3. Confirm app display name is `Life OS`.
4. Set `SUPABASE_URL` and `SUPABASE_ANON_KEY`.
5. Build:

   ```bash
   export SUPABASE_URL="https://YOUR_PROJECT_REF.supabase.co"
   export SUPABASE_ANON_KEY="YOUR_SUPABASE_ANON_KEY"
   BUILD_NAME=1.0.0 BUILD_NUMBER=1 ./scripts/build_ios_appstore.sh
   ```

6. Upload through Xcode Organizer or Transporter.
7. Complete App Store Connect:

   - App privacy answers
   - Privacy policy URL
   - Screenshots
   - Age rating
   - Support URL
   - Review notes
   - TestFlight testing

## Store Assets Still Needed

- Final app icon
- Android adaptive icon foreground/background
- iOS icon set
- Splash screen polish
- Phone screenshots in Arabic and English
- Short demo video optional
- Public privacy policy URL
- Public support/contact URL

## Before Public Launch

- Replace local fallback auth wording with production-only messaging.
- Add account deletion flow wired to Supabase.
- Add backup/export or cloud sync copy.
- Add crash reporting only after privacy policy and labels are updated.
- Run a real device test on at least one Android phone and one iPhone.
- Run TestFlight with 3-5 external testers.
- Verify all Arabic text fits on small phones.
