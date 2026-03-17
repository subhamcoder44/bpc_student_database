-- ============================================================
-- Student Database Management System
-- MySQL Schema + Seed Data
-- ============================================================

CREATE DATABASE IF NOT EXISTS student_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE student_db;

-- ─── Teachers Table ───────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS teachers (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  name         VARCHAR(100)  NOT NULL,
  email        VARCHAR(100)  NOT NULL UNIQUE,
  password     VARCHAR(255)  NOT NULL,
  subject      VARCHAR(100),
  department   VARCHAR(50),
  created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ─── Students Table ───────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS students (
  id               INT AUTO_INCREMENT PRIMARY KEY,
  name             VARCHAR(100)  NOT NULL,
  roll_no          VARCHAR(50)   NOT NULL UNIQUE,
  registration_no  VARCHAR(50)   NOT NULL UNIQUE,
  department       VARCHAR(50)   NOT NULL,
  semester         INT           NOT NULL,
  gender           VARCHAR(10),
  dob              DATE,
  phone            VARCHAR(20),
  email            VARCHAR(100)  NOT NULL UNIQUE,
  address          TEXT,
  guardian_name    VARCHAR(100),
  guardian_phone   VARCHAR(20),
  blood_group      VARCHAR(10),
  admission_year   INT,
  photo            VARCHAR(255),
  password         VARCHAR(255)  NOT NULL,
  created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ─── Results Table ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS results (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  student_id   INT NOT NULL,
  semester     INT NOT NULL,
  subject_name VARCHAR(100) NOT NULL,
  marks        INT NOT NULL,
  total_marks  INT DEFAULT 100, -- Assuming each subject is out of 100
  grade        VARCHAR(2),
  created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE
);

-- ─── Attendance Table ─────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS attendance (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  student_id   INT NOT NULL,
  status       ENUM('Present', 'Absent') NOT NULL,
  date         DATE NOT NULL,
  created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
  UNIQUE KEY unique_attendance (student_id, date)
);

-- ─── Indexes ─────────────────────────────────────────────────────────────────
CREATE INDEX idx_department ON students(department);
CREATE INDEX idx_semester   ON students(semester);
CREATE INDEX idx_email      ON students(email);
CREATE INDEX idx_result_student ON results(student_id);
CREATE INDEX idx_attendance_date ON attendance(date);
CREATE INDEX idx_attendance_student ON attendance(student_id);
