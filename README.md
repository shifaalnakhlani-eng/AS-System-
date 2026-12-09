# AIU Healthcare Appointment System (AS)

A web-based healthcare appointment booking and consultation management system for the Albukhary International University (AIU) clinic. This repository contains the recovered **PHP implementation** for XAMPP. The public landing page can render from these files. The repository includes a MariaDB schema reconstructed for the recovered PHP code and a fictional local demo seed.

> **Note:** The project's specification documents describe a Node/Express + React stack. This repository is the PHP/XAMPP implementation, not that stack.

## Features

- Role-based access control (RBAC) with six roles:
  - **Student / Staff:** browse slots, book, view appointments, view medical records, manage profile
  - **Doctor / Mental Health Provider:** dashboard, appointments, schedule, consultations
  - **Clinic Staff:** check-in queue, walk-in registration, appointment management
  - **Clinic Admin:** dashboard, user management, reports, audit logs
- Appointment lifecycle: pending, confirmed, checked in, completed, cancelled, no-show, rescheduled
- Role-specific navigation and dashboards
- Flash messages, modals, and a responsive light/dark UI

## Tech Stack

- PHP (runs on Apache via XAMPP)
- MySQL / MariaDB
- HTML, CSS, and vanilla JavaScript

## Requirements

- [XAMPP](https://www.apachefriends.org/) with Apache and MySQL/MariaDB
- A web browser
- Git (optional)

## Installation

1. **Clone the repository into XAMPP's web root**

   ```bash
   cd /path/to/xampp/htdocs
   git clone https://github.com/shifaalnakhlani-eng/AS-System-.git as-system
   ```

   On Windows this is usually `C:\xampp\htdocs`.

2. **Start Apache and MySQL** from the XAMPP Control Panel.

3. **Create and populate the database**

   - Open [phpMyAdmin](http://localhost/phpmyadmin).
   - Create a new database named `appointment_system_db`.
   - Import [database/schema.sql](database/schema.sql) into that database using phpMyAdmin or the MySQL CLI.

4. **Configure the application**

   - Review `config/db.php`. It is preconfigured for a default local XAMPP setup (`DB_HOST = 'localhost'`, `DB_USER = 'root'`, `DB_PASS = ''`, `DB_NAME = 'appointment_system_db'`). Update these values if your local MySQL credentials differ.
   - Check `BASE_URL` in `config/constants.php`. For a default XAMPP install it should be:

     ```
     http://localhost/as-system
     ```

5. **Open the app**

   ```
   http://localhost/as-system/
   ```

## Project Structure

```text
as-system/
├── admin/                Clinic Staff and Clinic Admin pages
├── patient/              Student and Staff pages
├── provider/             Doctor and Mental Health Provider pages
├── auth/                 Login, register, logout, password reset
├── includes/             Shared code (header, footer, functions, icons, session, RBAC, audit log)
├── config/               Constants and database connection (constants.php, db.php)
├── assets/               CSS, JavaScript, and images
├── tools/                Local development seed and password-reset helper scripts
├── index.php             Landing page
├── demo.php              UI component showcase page
├── test_components.php   Component test page
└── test_icons.php        Icon test page
```

## Roles and Default Landing Pages

| Role | Landing page |
|------|--------------|
| Student, Staff | `patient/dashboard.php` |
| Doctor, Mental Health Provider | `provider/dashboard.php` |
| Clinic Staff | `admin/staff_dashboard.php` |
| Clinic Admin | `admin/admin_dashboard.php` |

## Local demo and verification

Create a separate database named `appointment_system_demo`, apply the schema, and set `AIU_DB_NAME` to it. Pass a password of at least 16 characters to `php tools/seed_demo.php` over standard input. It creates six fictional accounts with the local parts `student`, `staff`, `doctor`, `counsellor`, `reception`, and `admin` under `example.invalid`. It also creates demo availability for both providers.

Start the PHP app. To use PHP's built-in server locally, set `AIU_BASE_URL=http://127.0.0.1:8095`, then run `php -S 127.0.0.1:8095` from the root. On a freshly seeded database run `python tools/smoke_demo.py`. The smoke test covers role-specific login, booking, the doctor and admin views, access restrictions, and the appointment audit trail. An additional local admin check confirmed the appointment moved from Confirmed to Checked In and wrote status history.

## Local browser previews

Captured at 3200 by 1960 pixels in Playwright using a separate MariaDB instance and fictional demonstration accounts.

![Public landing page](previews/landing.png)

![Student dashboard with fictional appointment](previews/student-dashboard.png)

![Doctor dashboard with fictional demonstration data](previews/doctor-dashboard.png)

![Administrator dashboard on the local demo instance](previews/admin-dashboard.png)

## Testing Scenario: No-Show

1. Create or find a `CONFIRMED` appointment whose time has passed.
2. Do not check the patient in.
3. As Clinic Staff or Clinic Admin, mark the appointment as **No Show** in Appointment Management (`admin/appointment_management.php`).
4. Confirm that:
   - the status changes to `NO_SHOW`,
   - the change appears in `appointment_status_history` and audit logs (`admin/audit_logs.php`),
   - the no-show count updates in reports (`admin/reports.php`).

## Security Notes

- Never commit real database credentials, `.env` files, keys, or certificates.
- Change all default passwords before any real deployment.
- Self-service password reset is disabled pending a verified email delivery flow.
- Use only dummy data. The system handles health data covered by Malaysia's PDPA.

## Source attribution

The restored modules match the local original project archive and the [upstream PHP project](https://github.com/Abdulkarem-04/as-system).
