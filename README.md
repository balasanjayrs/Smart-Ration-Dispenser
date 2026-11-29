# Smart-Ration-Dispenser
An IoT-based smart ration dispensing system designed to improve transparency, accuracy and efficiency in the Public Distribution System (PDS)

The system integrates RFID authentication, fingerprint
verification, automated weighing and dispensing to improve
transparency, accuracy and efficiency in ration distribution.

## Key Features

- RFID-based ration card authentication.
- Fingerprint-based user verification.
- Automated ration dispensing.
- Load cell-based weight measurement.
- Category-based ration quota management.
- Online and offline payment tracking.
- Real-time transaction management.
- User and Government dashboards.

## Technologies Used

### Hardware
- ESP32
- RC522 RFID Reader
- R307S Fingerprint Sensor
- Load Cell
- HX711 Module
- Stepper Motors
- ULN2003 Motor Drivers

### Software
- Node.js
- Express.js
- MySQL
- HTML
- CSS
- JavaScript

### Development Tools
- Visual Studio Code
- MySQL Workbench
- Git and GitHub

## System Workflow

1. Ration card is scanned using RFID.
2. User identity is verified using fingerprint authentication.
3. Available ration quota is retrieved from the database.
4. User selects the required commodities.
5. The system dispenses the selected quantity.
6. Weight and transaction details are recorded.

## Project Status

Hardware integration and software development
have been completed, with further improvements planned.

## Future Enhancements

- Mobile application integration.
- Cloud-based deployment.
- Hardware fault and tamper detection.
