# QGHS CONNECT

QGHS CONNECT is a school management starter for Quirino General High School. It includes a responsive website, installable Progressive Web App (PWA), Express API, PostgreSQL schema, and Docker Compose setup.

## Individual account security

Every user has an individual email and password. Supported roles: ADMIN, STAFF, STUDENT, PARENT.

- Public sign-up is disabled; there is no public registration endpoint.
- Only an authenticated ADMIN can create accounts or disable accounts.
- Passwords are hashed with bcrypt (12 rounds); plain-text passwords are not stored.
- Sign-in issues a signed bearer token that expires after 8 hours.
- Password changes require the current password and a new password of at least 12 characters.
- Initial ADMIN is bootstrapped from private server environment variables. No default admin password is embedded in this repository.
- Student profile API is limited to the linked student's own record. Parent API returns only children explicitly linked in parent_student_links.
- Staff/admin data routes require authentication and role authorization.

This is a starter, not a fully audited production school information system. Configure HTTPS, password recovery, verified parent-child linking, audit logging, secure session storage, and school-approved provisioning before using real student data.

## Initial administrator setup

1. Copy \`.env.example\` to \`.env\` on the private server.
2. Set a unique \`ADMIN_EMAIL\` and \`ADMIN_PASSWORD\` (at least 16 characters).
3. Set a random \`JWT_SECRET\` (at least 32 characters), strong database password, and device token.
4. Never commit the private \`.env\` file.
5. Start the API. On first startup it creates the ADMIN account if that email does not exist. It will not overwrite an existing admin password.

Sign in at \`login.html\`. There is no public admin sign-up. Admin creates separate staff, student, and parent accounts through authenticated \`POST /api/accounts\`.

## API endpoints

- \`POST /api/auth/login\` — email/password login
- \`GET /api/auth/me\` — current account
- \`POST /api/auth/change-password\` — change own password
- \`POST /api/accounts\` — ADMIN only, create an account
- \`GET /api/accounts\` — ADMIN only, list accounts (no password hashes)
- \`PATCH /api/accounts/:id/status\` — ADMIN only, activate/deactivate account
- \`GET /api/portal/me\` — STUDENT only, own student profile
- \`GET /api/portal/children\` — PARENT only, linked children
- \`GET/POST /api/students\` — ADMIN/STAFF only
- \`GET /api/attendance\` — ADMIN/STAFF only
- \`POST /api/attendance/events\` — fingerprint device only, requires \`x-device-token\`

Authenticated API calls use \`Authorization: Bearer <token>\`. The browser prototype stores its token in local storage; production should use secure HttpOnly cookies with CSRF protection.

## Website and mobile app

- Landing: \`index.html\`
- Sign in: \`login.html\`
- Dashboard: \`dashboard.html\`
- PWA manifest: \`app.webmanifest\`
- Offline shell: \`service-worker.js\`

After deployment over HTTPS, install the PWA using the browser's Install App / Add to Home Screen option. This is an installable web app, not a separately compiled native APK. Only the static app shell is cached; login and live data require the API.

## Docker and database

The PostgreSQL schema is \`backend/schema.sql\`. The API container needs \`JWT_SECRET\`, \`ADMIN_EMAIL\`, and \`ADMIN_PASSWORD\` in addition to the database and device secrets; Docker Compose passes these private values into the API container.

For an **existing database volume**, Docker's initialization scripts do not run again automatically. From the repository folder, apply the updated schema once:

\`\`\`bash
docker compose exec -T db psql -U qghs_app -d qghs_connect < backend/schema.sql
\`\`\`

Then restart the API:

\`\`\`bash
docker compose up -d --build api
\`\`\`

The schema uses idempotent table and column creation statements for the account fields and parent-child link table.

For a new installation, start Docker Compose after configuring the private \`.env\` file:

\`\`\`bash
docker compose up -d --build
\`\`\`

Check \`http://localhost:3000/api/health\`. Keep PostgreSQL private and expose the API only through an HTTPS reverse proxy. GitHub Pages hosts static files only; it does not run Express, PostgreSQL, Docker, fingerprint services, or email delivery.

## Fingerprint and classroom status

The device event route is still a hardware integration placeholder. Classroom-to-reader mapping and the classroom attendance model must be finalized after confirming the actual reader installation. Do not treat demo attendance data as live attendance.

## Privacy checklist

Before real school use, complete security review, HTTPS, secure session storage, account recovery, verified parent-child linking, audit logs, private photo storage, backups, retention rules, school approval, consent/notice, and applicable Philippine data-protection requirements. Keep student and biometric information out of public static files and Git history.
