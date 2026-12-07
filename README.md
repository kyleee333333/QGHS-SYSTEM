# QGHS CONNECT

A school attendance and management starter for Quirino General High School. This repository includes a responsive browser dashboard, an Express API, PostgreSQL schema, and Docker Compose deployment.

## Included

- Dashboard overview and attendance summaries
- Student records, search, grade filter, and add-student form
- Attendance event list, filters, and CSV export
- Two fingerprint reader roles: **ENTRANCE-01** and **EXIT-01**
- Admin fingerprint-enrollment workflow placeholder
- Express API, PostgreSQL tables, health check, and device-token protection
- Docker Compose with a private database network
- GitHub Pages workflow for the static dashboard

## Demo vs production

The root `index.html` is a front-end demo. Sample records and browser actions use this browser's LocalStorage; they are not automatically synchronized with the live API yet. The fingerprint registration page prepares an enrollment request only. Real enrollment requires a secured local enrollment service and supported sensor firmware.

Do not use sample records as actual student data. Before production, configure administrator authentication and role permissions, audit logging, HTTPS, backups, privacy notices/consent, retention rules, and school approval. Keep biometric templates on the local sensor where feasible; do not send raw fingerprint images or templates to the cloud. Store only a sensor-side reference in the database.

## Publish the dashboard with GitHub Pages

1. Open the repository's **Settings → Pages**.
2. Under **Build and deployment → Source**, choose **GitHub Actions**.
3. Pushes to `main` will publish the root `index.html`.
4. The website will appear at `https://kyleee333333.github.io/QGHS-SYSTEM/` after the workflow succeeds.

GitHub Pages hosts the static dashboard only. It does not run the API, PostgreSQL, or fingerprint service.

## Run API + PostgreSQL with Docker

1. Install Docker Desktop.
2. Copy `.env.example` to `.env`.
3. Replace both example secrets with long random values. Never commit `.env`.
4. Start services:

```bash
docker compose up -d --build
```

5. Check `http://localhost:3000/api/health`.
6. Stop with `docker compose down`. Data remains in the named volume. `docker compose down -v` permanently deletes that database volume.

The API binds to localhost by default. Put it behind a properly configured HTTPS reverse proxy before remote use. Do not expose PostgreSQL (5432) or the API port (3000) directly to the public internet.

### Firewall baseline (Ubuntu server with UFW)

Allow SSH only from a trusted management network where possible, and expose only the reverse-proxy ports:

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
sudo ufw status
```

If your SSH uses a different port, allow that port before enabling UFW. Do not add public rules for 3000 or 5432. These commands are a starting point; adapt SSH access to the server provider and school network policy.

## API endpoints

- `GET /api/health` — API and database health
- `GET /api/students` — list students
- `POST /api/students` — add a student
- `GET /api/attendance?limit=100` — recent attendance events
- `POST /api/attendance/events` — submit an event from a trusted device; requires `x-device-token`

Example device event:

```json
{
  "device_id": "ENTRANCE-01",
  "fingerprint_id": "sensor-template-reference",
  "event_type": "ENTRANCE"
}
```

Use `EXIT-01` with `EXIT` for the exit reader. The backend resolves the sensor-side reference to a student record before saving the event.

## Two-reader hardware integration

The intended arrangement is one ESP32 controller with two independent UART fingerprint readers:
- Entrance reader: `ENTRANCE-01`
- Exit reader: `EXIT-01`

The ESP32 firmware must identify which reader produced a match, map the sensor template ID to the enrolled student reference, and POST the event to `/api/attendance/events` with the device token. Confirm the exact sensor model, UART voltage levels, power requirements, and pinout before wiring. Do not connect both readers to the same UART pins.

Enrollment must be restricted to authorized staff and performed at school under an approved consent and privacy process. The dashboard's current enrollment button is a placeholder, not a live fingerprint capture implementation.

## Security notes

- Keep `.env`, database credentials, and device tokens out of Git.
- Use HTTPS for remote API traffic and rotate device tokens if exposed.
- Restrict CORS to the real dashboard origin.
- Keep the database on a private network and back it up.
- Add real administrator login, least-privilege roles, audit logs, and appropriate privacy controls before handling actual student information.
- Follow applicable school policies and Philippine data-protection requirements before collecting attendance or biometric data.
