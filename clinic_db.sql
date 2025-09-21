-- clinic_db_schema.sql
-- Create database and schema for Clinic Booking System

DROP DATABASE IF EXISTS clinic_db;
CREATE DATABASE clinic_db
  CHARACTER SET = 'utf8mb4'
  COLLATE = 'utf8mb4_unicode_ci';

USE clinic_db;

-- Table: specialties (list of doctor specialties)
CREATE TABLE specialties (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE
);

-- Table: doctors
CREATE TABLE doctors (
  id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  phone VARCHAR(30),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Many-to-many: doctor_specialties
CREATE TABLE doctor_specialties (
  doctor_id INT NOT NULL,
  specialty_id INT NOT NULL,
  PRIMARY KEY (doctor_id, specialty_id),
  FOREIGN KEY (doctor_id) REFERENCES doctors(id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (specialty_id) REFERENCES specialties(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- Table: patients
CREATE TABLE patients (
  id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  birth_date DATE,
  email VARCHAR(255),
  phone VARCHAR(30),
  address VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY unique_patient_contact (email, phone)
);

-- Table: appointment_statuses (lookup)
CREATE TABLE appointment_statuses (
  id INT AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(20) NOT NULL UNIQUE, -- e.g., scheduled, canceled, completed
  description VARCHAR(255)
);

INSERT INTO appointment_statuses (code, description) VALUES
  ('scheduled', 'Appointment scheduled'),
  ('completed', 'Appointment completed'),
  ('canceled', 'Appointment canceled'),
  ('no_show', 'Patient did not show up');

-- Table: appointments
CREATE TABLE appointments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id INT NOT NULL,
  doctor_id INT NOT NULL,
  scheduled_start DATETIME NOT NULL,
  scheduled_end DATETIME NOT NULL,
  status_id INT NOT NULL DEFAULT 1,
  reason VARCHAR(500),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (doctor_id) REFERENCES doctors(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (status_id) REFERENCES appointment_statuses(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_time CHECK (scheduled_end > scheduled_start)
);

-- Optional: prescriptions table (one-to-many from appointments)
CREATE TABLE prescriptions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  appointment_id INT NOT NULL,
  medication VARCHAR(255) NOT NULL,
  dosage VARCHAR(255),
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- Helpful indexes
CREATE INDEX idx_appointments_patient ON appointments(patient_id);
CREATE INDEX idx_appointments_doctor ON appointments(doctor_id);
CREATE INDEX idx_appointments_start ON appointments(scheduled_start);

-- Seed some sample data for testing
INSERT INTO specialties (name) VALUES ('General Practice'), ('Dentistry'), ('Pediatrics');

INSERT INTO doctors (first_name, last_name, email, phone) VALUES
  ('Alice', 'Mugabe', 'alice.mugabe@example.com', '+254700000001'),
  ('Brian', 'Otieno', 'brian.otieno@example.com', '+254700000002');

INSERT INTO doctor_specialties (doctor_id, specialty_id) VALUES
  (1, 1), (2, 1), (2, 3);

INSERT INTO patients (first_name, last_name, birth_date, email, phone, address) VALUES
  ('Grace', 'Njau', '1990-05-12', 'grace.njau@example.com', '+254700000011', 'Nairobi'),
  ('Mark', 'Karanja', '1984-11-01', 'mark.karanja@example.com', '+254700000012', 'Nairobi');

INSERT INTO appointments (patient_id, doctor_id, scheduled_start, scheduled_end, status_id, reason) VALUES
  (1, 1, '2025-09-25 09:00:00', '2025-09-25 09:30:00', 1, 'Routine checkup'),
  (2, 2, '2025-09-26 10:00:00', '2025-09-26 10:30:00', 1, 'Toothache');

