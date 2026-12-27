# Local development on Ubuntu

1. Install Node.js 22+ and PostgreSQL 16+.
2. Create a database and dedicated database user; do not use the PostgreSQL superuser for the application.
3. Apply `db/migrations/0001_foundation.sql` using a migration/owner role.
4. Copy `.env.example` to `.env`, set `DATABASE_URL`, `WEB_ORIGIN` and a strong `SESSION_SECRET`.
5. Run `npm install`, then `npm run dev`.

The web app is a visual foundation preview. The onboarding dialog is intentionally labelled preview-only until authentication, transactional organization creation and authorization are implemented.
