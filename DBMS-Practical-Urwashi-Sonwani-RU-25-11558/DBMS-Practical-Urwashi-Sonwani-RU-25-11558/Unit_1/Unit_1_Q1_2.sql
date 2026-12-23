-- Name: Urwashi Sonwani
-- Roll Number: RU_25_11558
-- Unit Number: 1
-- Question Number: 1.2
-- Practical Title: Relational Database Design for a Clinic
-- Platform: PostgreSQL

-- Clinic database: patients, doctors, appointments, prescriptions and billing.
DROP TABLE IF EXISTS billing, prescription, appointment, doctor, patient CASCADE;

CREATE TABLE patient (
    patient_id      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name       VARCHAR(100) NOT NULL,
    date_of_birth   DATE,
    phone           VARCHAR(15) UNIQUE,
    email           VARCHAR(120) UNIQUE,
    address         TEXT
);

CREATE TABLE doctor (
    doctor_id       INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    doctor_name     VARCHAR(100) NOT NULL,
    specialization  VARCHAR(80) NOT NULL,
    phone           VARCHAR(15) UNIQUE
);

CREATE TABLE appointment (
    appointment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id     INTEGER NOT NULL REFERENCES patient(patient_id),
    doctor_id      INTEGER NOT NULL REFERENCES doctor(doctor_id),
    appointment_at TIMESTAMP NOT NULL,
    status         VARCHAR(20) NOT NULL DEFAULT 'Scheduled'
                   CHECK (status IN ('Scheduled','Completed','Cancelled')),
    reason         TEXT
);

CREATE TABLE prescription (
    prescription_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    appointment_id  INTEGER NOT NULL REFERENCES appointment(appointment_id),
    medicine_name   VARCHAR(100) NOT NULL,
    dosage          VARCHAR(60) NOT NULL,
    duration_days   INTEGER CHECK (duration_days > 0),
    instructions    TEXT
);

CREATE TABLE billing (
    bill_id         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    appointment_id  INTEGER NOT NULL UNIQUE REFERENCES appointment(appointment_id),
    consultation_fee NUMERIC(10,2) NOT NULL CHECK (consultation_fee >= 0),
    medicine_fee     NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (medicine_fee >= 0),
    paid             BOOLEAN NOT NULL DEFAULT FALSE,
    bill_date        DATE NOT NULL DEFAULT CURRENT_DATE
);

-- Sample records
INSERT INTO patient(full_name,date_of_birth,phone,email,address) VALUES
('Aarav Sharma','2002-04-10','9000000001','aarav@example.com','Durg'),
('Meera Verma','2001-08-21','9000000002','meera@example.com','Bhilai');

INSERT INTO doctor(doctor_name,specialization,phone) VALUES
('Dr. R. Patel','General Medicine','9111111111'),
('Dr. S. Gupta','Dermatology','9222222222');

INSERT INTO appointment(patient_id,doctor_id,appointment_at,status,reason) VALUES
(1,1,'2026-12-20 10:00','Completed','Regular check-up'),
(2,2,'2026-12-21 11:30','Scheduled','Skin consultation');

INSERT INTO prescription(appointment_id,medicine_name,dosage,duration_days,instructions) VALUES
(1,'Medicine A','1 tablet twice daily',5,'After meals'),
(2,'Medicine B','Apply as directed',7,'External use only');

INSERT INTO billing(appointment_id,consultation_fee,medicine_fee,paid) VALUES
(1,500,150,TRUE),
(2,600,0,FALSE);

-- Example query: appointment details with patient and doctor names.
SELECT a.appointment_id, p.full_name AS patient, d.doctor_name AS doctor,
       a.appointment_at, a.status
FROM appointment a
JOIN patient p ON p.patient_id = a.patient_id
JOIN doctor d ON d.doctor_id = a.doctor_id
ORDER BY a.appointment_at;

-- Data dictionary (summary):
-- patient: patient_id (PK), full_name, date_of_birth, phone, email, address
-- doctor: doctor_id (PK), doctor_name, specialization, phone
-- appointment: appointment_id (PK), patient_id (FK), doctor_id (FK), appointment_at, status, reason
-- prescription: prescription_id (PK), appointment_id (FK), medicine_name, dosage, duration_days, instructions
-- billing: bill_id (PK), appointment_id (FK/UNIQUE), fees, paid, bill_date
--
-- Schema means the defined structure (tables, columns, constraints).
-- Instance means the actual rows stored at a particular time.
-- A DBMS reduces redundancy through shared tables, improves consistency with
-- constraints, supports concurrent transactions, and provides backup/recovery.
