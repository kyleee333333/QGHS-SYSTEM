CREATE TABLE IF NOT EXISTS students (
  student_id VARCHAR(40) PRIMARY KEY,
  full_name VARCHAR(160) NOT NULL,
  grade_level VARCHAR(20),
  section VARCHAR(80),
  -- Store only a sensor-side template reference, never fingerprint images/templates.
  fingerprint_ref VARCHAR(80) UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS attendance_events (
  id BIGSERIAL PRIMARY KEY,
  student_id VARCHAR(40) NOT NULL REFERENCES students(student_id),
  device_id VARCHAR(40) NOT NULL CHECK (device_id IN ('ENTRANCE-01','EXIT-01')),
  event_type VARCHAR(12) NOT NULL CHECK (event_type IN ('ENTRANCE','EXIT')),
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_attendance_recorded_at ON attendance_events(recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_attendance_student ON attendance_events(student_id, recorded_at DESC);