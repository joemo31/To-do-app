# Life OS Privacy Policy

Effective date: 2026-06-02

Life OS is a productivity, habit tracking, project planning, and AI-assisted life management app.

This draft is prepared for store launch planning. Before publishing, host the final version at a public URL and replace company/contact placeholders.

## Data We Collect

Life OS may collect the following data when cloud features are enabled:

- Account information: email address and display name
- User content: tasks, habits, notes, projects, plan steps, AI-generated plans, links, resources, and attachments
- Usage and progress data: completion dates, streaks, missed days, calendar progress, and project progress
- Technical data: app version and basic diagnostics if crash reporting is enabled later

The current local development build stores data on the device. Production builds can use Supabase for authentication and cloud sync.

## How We Use Data

We use data to:

- Provide task, habit, and project management features
- Show streaks, analytics, reports, and dashboards
- Save user preferences such as language and reminder settings
- Sync user data across devices when cloud sync is enabled
- Generate AI-assisted plans and resource suggestions when the user asks for them
- Improve reliability and troubleshoot issues

## AI Features

When a user asks the AI assistant to generate a plan, the goal or task text may be sent to an AI backend. The backend may use AI and search providers to produce:

- Roadmaps
- Step-by-step plans
- Schedules
- Learning resources
- Links and video suggestions

Do not enter sensitive personal information into the AI assistant unless you are comfortable sending that information to the configured backend.

## Data Sharing

We do not sell personal data.

We may share data with service providers that help operate the app, such as:

- Supabase for authentication, database, and storage
- AI/search providers used to generate plans and resources
- Hosting or support providers

These providers process data only to provide app functionality.

## Tracking and Advertising

Life OS does not currently include ads and does not track users across other companies' apps or websites for advertising.

If analytics, ads, or tracking are added later, this policy and the store privacy disclosures must be updated before release.

## Data Retention

User data is kept while the account is active or as needed to provide app functionality. Users should be able to request deletion of their account and cloud data once production cloud sync is enabled.

## Security

Life OS uses platform secure storage for local secrets. Production cloud data should be protected by Supabase Row Level Security and HTTPS.

No method of storage or transmission is perfectly secure, but the app is designed to reduce unnecessary data exposure.

## Children's Privacy

Life OS is not intended for children under 13. If the app is offered to younger users in a specific country, additional consent and compliance work may be required.

## User Choices

Users can:

- Choose Arabic or English
- Sign out
- Use local-only development mode when cloud credentials are absent
- Request deletion of cloud account data after production account deletion is implemented

## Contact

For privacy questions, contact:

`support@example.com`

Replace this with the real support email before publishing.
