CREATE TABLE IF NOT EXISTS students (
 student_id VARCHAR(40) PRIMARY KEY, full_name VARCHAR(160) NOT NULL, grade_level VARCHAR(20), section VARCHAR(80),
 lrn VARCHAR(20) UNIQUE, photo_url TEXT, parent_email VARCHAR(254), fingerprint_ref VARCHAR(80) UNIQUE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
ALTER TABLE students ADD COLUMN IF NOT EXISTS lrn VARCHAR(20);
ALTER TABLE students ADD COLUMN IF NOT EXISTS photo_url TEXT;
ALTER TABLE students ADD COLUMN IF NOT EXISTS parent_email VARCHAR(254);
CREATE TABLE IF NOT EXISTS attendance_events (
 id BIGSERIAL PRIMARY KEY, student_id VARCHAR(40) NOT NULL REFERENCES students(student_id), device_id VARCHAR(40) NOT NULL,
 event_type VARCHAR(12) NOT NULL CHECK(event_type IN ('ENTRANCE','EXIT')), recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
ALTER TABLE attendance_events DROP CONSTRAINT IF EXISTS attendance_events_device_id_check;
ALTER TABLE attendance_events ADD CONSTRAINT attendance_events_device_id_check CHECK(device_id IN ('READER-01','READER-02'));
CREATE INDEX IF NOT EXISTS idx_attendance_recorded_at ON attendance_events(recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_attendance_student ON attendance_events(student_id,recorded_at DESC);
CREATE TABLE IF NOT EXISTS portal_accounts (
 id BIGSERIAL PRIMARY KEY, email VARCHAR(254) UNIQUE NOT NULL, password_hash TEXT NOT NULL,
 role VARCHAR(12) NOT NULL CHECK(role IN ('STUDENT','PARENT','STAFF','ADMIN')), student_id VARCHAR(40) REFERENCES students(student_id),
 is_active BOOLEAN NOT NULL DEFAULT TRUE, verified_at TIMESTAMPTZ, last_login_at TIMESTAMPTZ,
 password_changed_at TIMESTAMPTZ, created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
ALTER TABLE portal_accounts ADD COLUMN IF NOT EXISTS is_active BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE portal_accounts ADD COLUMN IF NOT EXISTS last_login_at TIMESTAMPTZ;
ALTER TABLE portal_accounts ADD COLUMN IF NOT EXISTS password_changed_at TIMESTAMPTZ;
CREATE INDEX IF NOT EXISTS idx_portal_accounts_email ON portal_accounts(lower(email));
CREATE TABLE IF NOT EXISTS parent_student_links (
 parent_account_id BIGINT NOT NULL REFERENCES portal_accounts(id) ON DELETE CASCADE,
 student_id VARCHAR(40) NOT NULL REFERENCES students(student_id) ON DELETE CASCADE,
 linked_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), PRIMARY KEY(parent_account_id,student_id)
);
CREATE TABLE IF NOT EXISTS interventions (
 id BIGSERIAL PRIMARY KEY, student_id VARCHAR(40) NOT NULL REFERENCES students(student_id), concern TEXT NOT NULL,
 support_action TEXT NOT NULL, assigned_staff VARCHAR(160), status VARCHAR(20) NOT NULL DEFAULT 'OPEN',
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS parent_notification_preferences (
 account_id BIGINT PRIMARY KEY REFERENCES portal_accounts(id) ON DELETE CASCADE,
 attendance_email BOOLEAN NOT NULL DEFAULT TRUE, absence_email BOOLEAN NOT NULL DEFAULT TRUE,
 late_email BOOLEAN NOT NULL DEFAULT TRUE, updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
