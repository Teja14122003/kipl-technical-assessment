-- ============================================================
-- Employee Attendance Portal — Database Schema + Seed
-- Run: psql -U postgres -d attendance_portal -f database.sql
-- ============================================================

-- Create database (run separately if needed)
-- CREATE DATABASE attendance_portal;

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- Drop existing tables (clean slate)
-- ============================================================
DROP TABLE IF EXISTS leave_requests CASCADE;
DROP TABLE IF EXISTS attendances CASCADE;
DROP TABLE IF EXISTS sessions CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- Drop existing ENUMs
DROP TYPE IF EXISTS attendance_status CASCADE;
DROP TYPE IF EXISTS leave_type_enum CASCADE;
DROP TYPE IF EXISTS leave_status_enum CASCADE;

-- ============================================================
-- ENUM Types
-- ============================================================
CREATE TYPE attendance_status AS ENUM ('checked_in', 'checked_out');
CREATE TYPE leave_type_enum   AS ENUM ('casual', 'sick', 'earned', 'maternity', 'paternity', 'unpaid');
CREATE TYPE leave_status_enum AS ENUM ('pending', 'approved', 'rejected');

-- ============================================================
-- Table: users
-- ============================================================
CREATE TABLE users (
  id           UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  username     VARCHAR(50)  NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  full_name    VARCHAR(100) NOT NULL,
  email        VARCHAR(150) NOT NULL UNIQUE,
  department   VARCHAR(100),
  is_active    BOOLEAN      NOT NULL DEFAULT TRUE,
  created_at   TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  updated_at   TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- Table: sessions
-- ============================================================
CREATE TABLE sessions (
  id               UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id          UUID         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token            VARCHAR(255) NOT NULL UNIQUE,
  expires_at       TIMESTAMPTZ  NOT NULL,
  last_activity_at TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  is_active        BOOLEAN      NOT NULL DEFAULT TRUE,
  created_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_sessions_token         ON sessions(token);
CREATE INDEX idx_sessions_user_active   ON sessions(user_id, is_active);

-- ============================================================
-- Table: attendances
-- ============================================================
CREATE TABLE attendances (
  id             UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id        UUID            NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  date           DATE            NOT NULL,
  check_in_time  TIMESTAMPTZ,
  check_out_time TIMESTAMPTZ,
  total_hours    NUMERIC(5, 2),
  status         attendance_status NOT NULL DEFAULT 'checked_in',
  created_at     TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
  updated_at     TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
  CONSTRAINT unique_user_date_attendance UNIQUE (user_id, date)
);

CREATE INDEX idx_attendances_user_date ON attendances(user_id, date);

-- ============================================================
-- Table: leave_requests
-- ============================================================
CREATE TABLE leave_requests (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID             NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  start_date  DATE             NOT NULL,
  end_date    DATE             NOT NULL,
  leave_type  leave_type_enum  NOT NULL,
  reason      TEXT             NOT NULL,
  status      leave_status_enum NOT NULL DEFAULT 'pending',
  created_at  TIMESTAMPTZ      NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ      NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_leave_requests_user ON leave_requests(user_id);

-- ============================================================
-- Seed: Demo users
-- Passwords are bcrypt hash of "password123"
-- ============================================================
INSERT INTO users (id, username, password_hash, full_name, email, department, is_active)
VALUES
  (
    uuid_generate_v4(),
    'john.doe',
    '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi',
    'John Doe',
    'john.doe@company.com',
    'Engineering',
    TRUE
  ),
  (
    uuid_generate_v4(),
    'jane.smith',
    '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi',
    'Jane Smith',
    'jane.smith@company.com',
    'Design',
    TRUE
  ),
  (
    uuid_generate_v4(),
    'alice.jones',
    '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi',
    'Alice Jones',
    'alice.jones@company.com',
    'Marketing',
    TRUE
  );

-- Note: The password hash above corresponds to "password123"
-- In production, generate proper hashes via bcrypt.
