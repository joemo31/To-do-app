# Life OS Product Plan

## Product Positioning

Life OS is a bilingual Arabic-first productivity and life management app for people who want daily execution, habit discipline, long-term projects, and AI-assisted planning in one organized system.

The app should feel premium, practical, and calm. The first screen is the working dashboard, not a marketing page. Users should be able to open the app and immediately see what matters today.

## Core User Outcomes

1. Know exactly what to do today.
2. Track habits and streaks without friction.
3. Turn vague goals into practical plans.
4. Manage long projects through branches and checklists.
5. Search across tasks, notes, resources, and AI output.
6. Keep Arabic and English users comfortable, including RTL support.

## Main Product Areas

### Dashboard

- Today tasks
- Overdue tasks
- Habit streaks
- Completion percentage
- Section summary
- Project progress
- AI suggestions
- Quick add
- Habit calendar
- Weekly progress report

### Planner

- Simple check tasks
- Task with plan, steps, notes, resources, reminders
- Habit tasks with daily/weekly streaks
- Section filters
- Global search across title, notes, steps, and resources
- Arabic starter templates

### Projects

Projects are structured as branches. Example:

- Project: Launch business
- Branches: research, finances, execution, marketing
- Each branch owns tasks and progress

### AI Coach

AI is a first-class feature, not a separate chatbot. It accepts a goal or task and returns:

- Practical roadmap
- Schedule
- Estimated effort
- Recommended habits
- Useful resources such as videos, courses, articles, tools, and books
- One-tap add to planner

The current app includes an offline assistant fallback so the product works immediately. Production should connect `AI_ASSISTANT_ENDPOINT` to a secure backend or Supabase Edge Function that calls the AI and search providers without exposing secrets in the mobile app.

### Settings

- Local signup/login
- Sign out
- Arabic and English language switching
- RTL support
- Secure local AI key storage
- Notification preference surface
- Cloud sync readiness
- Backup/restore readiness
- Starter template reset

## Starter Templates

The first install includes Arabic templates for:

- Health
- Religious
- Learning
- Business
- Family
- Charity
- Finance
- Personal Growth

The templates include all requested habits such as `جيم كل يوم`, `حفظ قرآن كل يوم`, `1000 استغفار`, `تعلم لغة جديدة`, `أكلم والدي كل يوم`, and business/charity/finance plans.

## Store Roadmap

### Version 0.1

- Local-first app foundation
- Login/signup gate using local secure storage
- Dashboard
- Planner
- Edit/delete tasks and plans
- Project branches
- Edit/delete projects
- AI coach fallback
- Arabic/English UI
- Secure key storage

### Version 0.2

- Real local database migration with Drift SQLite
- Local notifications
- Attachments through device file picker
- Backup export/import
- More analytics

### Version 0.3

- Supabase authentication
- Supabase sync
- Realtime multi-device sync
- Server-side AI/search assistant
- User account deletion and privacy export

### Store Release

- App icon and launch screen
- Privacy policy
- Terms of service
- Crash reporting
- Analytics consent
- App Store screenshots
- Play Store listing
- Android release signing
- iOS provisioning profile
