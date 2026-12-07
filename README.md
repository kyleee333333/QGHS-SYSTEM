# QGHS CONNECT

QGHS CONNECT is a school attendance and management starter for Quirino General High School. It includes a responsive dashboard, Express API, PostgreSQL schema, and Docker Compose setup.

## Features in this starter

- Admin dashboard and student records
- Student profile fields: student ID, LRN, grade, section, parent/guardian email, and student ID picture
- Separate student and parent portal preview screens
- Attendance history, search, filters, and CSV export
- QR / student-ID / manual attendance entry interface
- Two fingerprint readers; **both readers can record either IN or OUT**
- Per-student alternating attendance logic on the API, with a 15-second duplicate-scan guard
- Early-warning attendance-pattern review screen
- Supportive intervention tracking screen
- PostgreSQL schema for students, attendance, portal accounts, parent notification preferences, and interventions
- Docker Compose, API health check, device-token protection, and GitHub Pages workflow

## Two fingerprint readers: both IN and OUT

The two readers are identified as `READER-01` and `READER-02`. Neither reader is fixed as an entrance-only or exit-only device. Both send the matched student's sensor-side fingerprint reference to `POST /api/attendance/events`.

The API determines the next event for that student:
- No previous event, or previous event was EXIT → record ENTRANCE.
- Previous event was ENTRANCE → record EXIT.
- A repeat scan within 15 seconds is rejected as a duplicate.

Example request (requires `x-device-token`):

```json
{
  "device_id": "READER-01",
  "fingerprint_id": "sensor-template-reference"
}
```

The same request can come from `READER-02`; the student's event sequence is shared across both readers. The ESP32 firmware must identify the reader and send its device ID. Keep fingerprint templates on the sensor where feasible; do not upload raw fingerprint images/templates to the cloud.

## Student and parent portals

The current website contains separate student and parent portal preview panels:
- Student preview looks up a student ID and shows that student's demo profile and attendance.
- Parent preview looks up the parent/guardian email stored on a student record and shows linked demo students and a notification preference control.

**These are previews, not production-secure logins.** The portal account and notification-preference tables are included in the database schema, but account provisioning, password hashing/login, verified email, access-control enforcement, and actual email delivery still need to be implemented and tested before real student/parent use. Do not expose actual student records through the public GitHub Pages site.

The current ID-picture upload is a browser demo stored in local browser data. For production, use private file storage with access controls; do not store ID photos as public URLs.

## Early warning and interventions

The Early Warning screen currently flags demo attendance patterns (late and absent events) using a simple rule-based score. It is **not yet a trained AI prediction model** and must not be treated as a final judgment about a student. A school staff member must review flags and use supportive, confidential follow-up.

The intervention screen stores demo follow-up entries in the current browser. The database table is ready for a future authenticated intervention API.

## QR, student ID, and manual attendance

The attendance screen provides an ID/QR text-entry field and manual event control. A QR scanner can place the encoded student ID into this field. This is a manual/demo path; a camera-based QR reader and server-side authorization are still required for production.

## Publish the website with GitHub Pages

The dashboard is hosted at:

`https://kyleee333333.github.io/QGHS-SYSTEM/`

GitHub Pages hosts only the static front end. It does not run the Express API, PostgreSQL, fingerprint enrollment service, or email notification worker.

## Run API + PostgreSQL with Docker

1. Install Docker Desktop.
2. Copy `.env.example` to `.env`.
3. Replace the example secrets with long random values. Never commit `.env`.
4. Run:

```bash
docker compose up -d --build
```

5. Check `http://localhost:3000/api/health`.
6. Stop with `docker compose down`. The named database volume remains. `docker compose down -v` deletes it.

The API binds to localhost by default. Put it behind a properly configured HTTPS reverse proxy before remote use. Do not expose PostgreSQL (5432) or the API port (3000) directly to the public internet.

## API endpoints

- `GET /api/health` — API and database health
- `GET /api/students` — list student records (currently requires production authentication to be added)
- `POST /api/students` — add student record
- `GET /api/attendance?limit=100` — recent attendance events
- `POST /api/attendance/events` — trusted device event; requires `x-device-token`

## Security and deployment checklist

Before real school use, implement and test:
- Secure staff, student, and parent authentication with role-based access checks on every API route
- Verified parent-child linking and verified email notification preferences
- Email service integration and delivery logs
- Private ID-photo storage and restricted access
- Staff audit logs, backup/restore testing, retention rules, HTTPS, and least-privilege hosting
- Real camera QR scanning and the secured local fingerprint enrollment service
- Consent/notice and school approval for student data and biometric attendance

Keep `.env`, database credentials, and device tokens out of Git. Do not use demo records as actual student data. Follow school policy and applicable Philippine data-protection requirements.
