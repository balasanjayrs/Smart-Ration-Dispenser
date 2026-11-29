# RationX – Smart Ration Dispenser

An IoT-based Smart Ration Dispensing System designed to improve transparency, accuracy, security and efficiency in the Public Distribution System (PDS).

RationX integrates RFID authentication, fingerprint verification, automated commodity dispensing, weight measurement and digital transaction management to modernize traditional ration distribution.

---

##  Problem Statement

Traditional ration distribution systems face several challenges:

- Long waiting times and manual processes.
- Errors in ration quantity measurement.
- Lack of transaction transparency.
- Possibility of unauthorized access.
- Difficulty in tracking ration distribution and available quotas.

Smart_Ration  addresses these challenges through automated authentication, controlled commodity dispensing and digital transaction management.

---

##  Key Features

- RFID-based ration card authentication.
- Fingerprint-based user verification.
- Automated ration dispensing.
- Load cell-based weight measurement.
- Category-based ration quota management.
- Online and offline payment tracking.
- Real-time transaction management.
- User dashboard for ration information.
- Government dashboard for monitoring transactions.
- Database-driven ration and stock management.

---

##  Technologies Used

### Hardware Components

- ESP32
- RC522 RFID Reader
- R307S Fingerprint Sensor
- Load Cell
- HX711 Load Cell Amplifier
- 28BYJ-48 Stepper Motors
- ULN2003 Motor Drivers
- 74HC595 Shift Registers

### Software Technologies

- Node.js
- Express.js
- MySQL
- HTML
- CSS
- JavaScript

### Development Tools

- Visual Studio Code
- MySQL Workbench
- Git
- GitHub

---

##  System Architecture

Smart_Ration consists of four major layers:

**1. Hardware Layer**
- ESP32 acts as the main controller.
- RFID reader identifies ration cards.
- Fingerprint sensor verifies users.
- Load cell measures the dispensed quantity.
- Stepper motors control commodity dispensing.

**2. Backend Layer**
- Node.js and Express.js handle application logic.
- REST APIs connect the frontend, database and hardware.

**3. Database Layer**
- MySQL stores user details, ration card information, family members, product details, category quotas and transaction records.

**4. Frontend Layer**
- HTML, CSS and JavaScript provide the user interface.
- User and Government dashboards provide access to relevant information.

---

##  System Workflow

1. The ration card is scanned using the RFID reader.
2. The system verifies the ration card details against the database.
3. The user selects a family member.
4. Fingerprint authentication verifies the selected family member.
5. Available ration quota is retrieved from the database.
6. The user selects the required commodities.
7. The system calculates the eligible quantity and applicable price.
8. Stepper motors dispense the selected commodities.
9. The load cell measures the dispensed weight.
10. Transaction and payment details are recorded in MySQL.

---

##  Software Implementation

The software component is developed using Node.js, Express.js and MySQL.

### Backend
- REST API development.
- User authentication and verification workflows.
- Ration quota management.
- Product and transaction management.
- Hardware communication through API endpoints.

### Database
The MySQL database manages:

- Users
- Ration Cards
- Family Members
- Products
- Category Quotas
- Transactions
- Transaction Items
- Pending Dues

### Frontend
- User Portal
- Government Portal
- Ration availability information
- Transaction monitoring
- Dashboard-based data presentation

---

##  My Contribution

- Worked on backend development using Node.js and Express.js.
- Designed and managed the MySQL database.
- Developed REST APIs for application functionality.
- Integrated frontend components with backend services.
- Worked on RFID and fingerprint authentication workflows.
- Implemented ration quota and transaction management.
- Contributed to hardware and software integration.

---

##  Project Status

The hardware integration and software development have been completed, including RFID authentication, fingerprint verification, weight measurement, automated dispensing and web-based transaction management.

Further improvements and deployment enhancements are planned.

---

##  Future Enhancements

- Mobile application integration.
- Cloud-based deployment.
- Advanced hardware fault detection.
- Tamper detection and security improvements.
- Enhanced analytics and reporting.

---

##  Project Information

**Project Name:** Smart Ration Dispenser

**Domain:** Internet of Things (IoT), Embedded Systems and Full-Stack Development

**Database:** MySQL

**Backend:** Node.js and Express.js

**Controller:** ESP32

**Application:** Web-Based Management System

##  Project Demonstration & Proof

### 1. Main Website
![Main Website](screenshots/homepage.png)

### 2. Commodities Management
![Commodities Page](screenshots/commodities.png)

### 3. Final Hardware Prototype
![Final Prototype](screenshots/final-prototype.jpg)

## 🤝 Acknowledgement

This project was developed as an initiative to improve the efficiency, transparency and reliability of the Public Distribution System through IoT and automation.

---
