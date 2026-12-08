CREATE TABLE IF NOT EXISTS roles (
 role_id INT PRIMARY KEY, role_name VARCHAR(40) NOT NULL UNIQUE
) ENGINE=InnoDB;
INSERT IGNORE INTO roles VALUES (1,'STUDENT'),(2,'STAFF'),(3,'DOCTOR'),
 (4,'MENTALHEALTHPROVIDER'),(5,'CLINICSTAFF'),(6,'CLINICADMIN');

CREATE TABLE IF NOT EXISTS users (
 user_id INT PRIMARY KEY AUTO_INCREMENT, email VARCHAR(254) NOT NULL UNIQUE,
 password_hash VARCHAR(255) NOT NULL, role_id INT NOT NULL,
 is_active BOOLEAN NOT NULL DEFAULT TRUE, failed_login_attempts INT NOT NULL DEFAULT 0,
 locked_until DATETIME NULL, last_login_at DATETIME NULL,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (role_id) REFERENCES roles(role_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS patient_profiles (
 patient_id INT PRIMARY KEY AUTO_INCREMENT, user_id INT NOT NULL UNIQUE, full_name VARCHAR(160) NOT NULL,
 date_of_birth DATE NULL, phone VARCHAR(64) NULL, address TEXT NULL, emergency_contact VARCHAR(160) NULL,
 allergies TEXT NULL, medical_history_summary TEXT NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_at DATETIME NULL, FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS healthcare_providers (
 provider_id INT PRIMARY KEY AUTO_INCREMENT, user_id INT NOT NULL UNIQUE, full_name VARCHAR(160) NOT NULL,
 specialization VARCHAR(160) NOT NULL, license_number VARCHAR(100) NOT NULL UNIQUE,
 consultation_type ENUM('MEDICAL','MENTAL_HEALTH') NOT NULL, is_active BOOLEAN NOT NULL DEFAULT TRUE,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS provider_schedules (
 schedule_id INT PRIMARY KEY AUTO_INCREMENT, provider_id INT NOT NULL, day_of_week TINYINT NOT NULL,
 start_time TIME NOT NULL, end_time TIME NOT NULL, is_active BOOLEAN NOT NULL DEFAULT TRUE,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CHECK (day_of_week BETWEEN 1 AND 7 AND end_time > start_time),
 UNIQUE (provider_id, day_of_week, start_time), FOREIGN KEY (provider_id) REFERENCES healthcare_providers(provider_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS appointments (
 appointment_id INT PRIMARY KEY AUTO_INCREMENT, patient_id INT NOT NULL, provider_id INT NOT NULL,
 appointment_datetime DATETIME NOT NULL, duration_minutes SMALLINT NOT NULL DEFAULT 30,
 consultation_type ENUM('MEDICAL','MENTAL_HEALTH') NOT NULL,
 status ENUM('PENDING','CONFIRMED','CHECKED_IN','COMPLETED','CANCELLED','NO_SHOW','RESCHEDULED') NOT NULL DEFAULT 'PENDING',
 notes TEXT NULL, created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 active_slot DATETIME GENERATED ALWAYS AS (CASE WHEN status IN ('CANCELLED','NO_SHOW') THEN NULL ELSE appointment_datetime END) STORED,
 UNIQUE (provider_id, active_slot), KEY patient_schedule(patient_id, appointment_datetime),
 FOREIGN KEY (patient_id) REFERENCES patient_profiles(patient_id),
 FOREIGN KEY (provider_id) REFERENCES healthcare_providers(provider_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS appointment_status_history (
 history_id INT PRIMARY KEY AUTO_INCREMENT, appointment_id INT NOT NULL, old_status VARCHAR(20),
 new_status VARCHAR(20) NOT NULL, changed_by INT NOT NULL, reason TEXT NULL,
 changed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id),
 FOREIGN KEY (changed_by) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS consultation_records (
 consultation_id INT PRIMARY KEY AUTO_INCREMENT, appointment_id INT NOT NULL UNIQUE,
 patient_id INT NOT NULL, provider_id INT NOT NULL, chief_complaint TEXT, assessment TEXT,
 diagnosis TEXT, treatment_plan TEXT, follow_up TEXT, status VARCHAR(20) NOT NULL,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at DATETIME NULL,
 FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id),
 FOREIGN KEY (patient_id) REFERENCES patient_profiles(patient_id),
 FOREIGN KEY (provider_id) REFERENCES healthcare_providers(provider_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS patient_medical_history (
 history_id INT PRIMARY KEY AUTO_INCREMENT, patient_id INT NOT NULL, condition_name VARCHAR(160) NOT NULL,
 diagnosis_date DATE NULL, status VARCHAR(20) NOT NULL, notes TEXT NULL,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (patient_id) REFERENCES patient_profiles(patient_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS audit_logs (
 audit_id BIGINT PRIMARY KEY AUTO_INCREMENT, user_id INT NULL, event_type VARCHAR(100) NOT NULL,
 table_name VARCHAR(64), record_id INT, details TEXT, description TEXT GENERATED ALWAYS AS (details) STORED,
 old_value TEXT, new_value TEXT, ip_address VARCHAR(45),
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, KEY audit_time(created_at),
 FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB;
