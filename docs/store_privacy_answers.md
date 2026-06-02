# Store Privacy and Data Safety Draft

Use this as a starting point for Google Play Data Safety and Apple App Privacy. Final answers must match the exact production backend, SDKs, analytics, crash reporting, and AI/search providers used at release.

## Google Play Data Safety Draft

### Does the app collect or share user data?

Yes, if Supabase/cloud and AI features are enabled.

### Data Types

- Personal info: email address, name
- App activity: app interactions, task completion, habit progress
- App info and performance: crash logs if crash reporting is added
- User content: notes, tasks, projects, attachments, AI prompts, generated plans

### Data Use

- App functionality
- Account management
- Analytics only if explicitly added later
- Developer communications only if support/contact workflows are added

### Data Sharing

No sale of data. Data may be processed by service providers needed for app functionality:

- Supabase
- AI/search providers
- Hosting providers

### Security

- Data is transmitted over HTTPS
- Local secrets use secure storage
- Supabase Row Level Security should be enabled before production

### User Deletion

Before launch, implement and expose an account deletion request or self-service deletion flow.

## Apple App Privacy Draft

### Data Linked to User

Likely linked:

- Email address
- Name
- User content
- Product interaction/progress data

### Data Not Used for Tracking

The current product plan does not include third-party advertising or tracking.

### Required Privacy Policy URL

Apple requires a publicly accessible privacy policy URL. Host `docs/privacy_policy.md` on your website before submission.

### AI Prompt Disclosure

If AI prompts are transmitted to a backend or third-party AI provider, disclose user content collection and describe the purpose as app functionality.

## Production Decision Log

Complete before submission:

- Confirm whether crash reporting is enabled
- Confirm whether analytics is enabled
- Confirm whether attachments are synced to Supabase Storage
- Confirm whether AI prompts are stored or only processed transiently
- Confirm whether search history or AI resource searches are stored
- Confirm user deletion mechanism
