# AIU Healthcare Appointment System (AS)

A web-based healthcare appointment booking and consultation management system for the Albukhary International University clinic.

> Repository status: Documentation prepared for the PHP implementation. Application source files still need to be uploaded.

## Overview

The system is designed to streamline appointment scheduling, clinical workflows and access to medical records through role-based dashboards.

## Features

- Online appointment booking and management
- Six user roles: student, staff, doctor, mental health provider, clinic staff and clinic admin
- Provider scheduling and consultation management
- Patient medical records and appointment history
- Clinic check-in queues, reporting and audit logs
- Responsive light/dark interface

## Technology stack

| Layer | Technology |
| --- | --- |
| Backend | PHP |
| Database | MySQL / MariaDB |
| Frontend | HTML, CSS, vanilla JavaScript |
| Local environment | XAMPP / Apache |

This is the PHP implementation, rather than the Node/Express and React stack described in the original specification.

## Project structure

Expected structure after the application files are uploaded:

| Path | Purpose |
| --- | --- |
| admin/ | Clinic administration and staff workflows |
| patient/ | Student and staff dashboards |
| provider/ | Doctor and mental health provider workflows |
| auth/ | Authentication and registration |
| includes/ | Shared components, session handling and access control |
| config/ | Application configuration and database connection |
| assets/ | Stylesheets, scripts and images |
| tools/ | Local development helpers |
| index.php | Application landing page |
| demo.php | UI component showcase |
| test_components.php | Component testing |
| test_icons.php | Icon testing |

## Local setup

1. Install XAMPP and start Apache and MySQL.
2. Clone the repository into the XAMPP htdocs directory after the application files have been uploaded.
3. Create the database appointment_system_db and import the SQL schema and appropriate dummy seed data. The original README notes that the schema is not included.
4. Configure config/db.php and config/constants.php for your local environment.
5. Open the application at the corresponding localhost URL.

## Security and privacy

- Never publish real patient records, credentials, private keys or environment files.
- Use dummy data and change development passwords before deployment.
- Restrict development helper scripts and disable password-reset debugging before deployment.
- This documentation does not establish production readiness or regulatory compliance.

## Original author and rights

Abdulkarem Abubakar Ajogal (Abzed) — [@Abdulkarem-04](https://github.com/Abdulkarem-04).

Original license notice: All rights reserved. Obtain the necessary permission before redistributing the application.
