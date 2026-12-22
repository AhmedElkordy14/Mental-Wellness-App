<img width="602" height="1338" alt="Screenshot 2026-12-22 at 4 38 07 pm" src="https://github.com/user-attachments/assets/ccbb8dc2-6094-4cfb-b2f2-86556405720f" />
<img width="602" height="1338" alt="Screenshot 2026-12-22 at 4 37 52 pm" src="https://github.com/user-attachments/assets/1dab236f-eaec-4895-bbf3-d946b2e77efe" />
<img width="602" height="1338" alt="Screenshot 2026-12-22 at 4 36 38 pm" src="https://github.com/user-attachments/assets/3c42db64-1821-445f-9060-a1c2853a2314" />
# Mental Wellness App

A Flutter mobile app that gives users a free, private, preliminary psychological self-assessment.
Graduation project for the B.Sc. in Information Technology and Computing, Arab Open University (2026).

> This app is an initial screening tool. It does not provide a medical diagnosis.

## Features

- Account registration and login
- Choose from a list of psychological assessments
- Answer a short questionnaire and get an immediate result
- Assessment history with past results
- Account management (edit account, change password)
- Onboarding and splash screens

## Tech Stack

- **Flutter** and **Dart**
- **BLoC** for state management
- **SQLite** for local data storage
- **JSON** files for assessment questions
- **Decision Tree**-based assessment logic

## Project Structure

```
lib/
├── core/        # database, security, services, theme, shared widgets
└── features/    # auth, account, assessments, history, home, onboarding, splash
```

## Development Process

Built following the Waterfall model: requirements analysis, UML design (use case, activity, sequence, ER and class diagrams), implementation, and white-box and black-box testing on an Android device.

## Getting Started

Requirements: Flutter SDK and Android Studio (or an Android device/emulator).

```
git clone https://github.com/AhmedElkordy14/Mental-Wellness-App.git
cd Mental-Wellness-App
flutter pub get
flutter run
```

## Screenshots

(Drag your screenshots here)

## Author

Ahmed Elkordy – [LinkedIn](https://linkedin.com/in/AhmedElkordy14)
