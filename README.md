
# Privacy-First Health Tracking App

This Flutter app helps you track your health and nutrition while keeping your data private and under your control.

## Features
- Google Sign-In authentication
- Google Fit REST API integration (steps, calories, active minutes)
- Google Drive (AppDataFolder) for user-owned data backup
- Manual meal logging with macro breakdown
- Add custom food items
- Nutrition label photo capture and ML Kit OCR extraction
- Offline support with local sqflite storage and Drive sync
- Dashboard, Add Food, View Logs, and Profile screens
- No backend or subscriptions; all data is user-owned

## Getting Started
1. Install Flutter: https://docs.flutter.dev/get-started/install
2. Run `flutter pub get` to install dependencies
3. Run the app: `flutter run`

## Notes
- You may need to configure Google APIs and OAuth consent screen for Google Sign-In, Fit, and Drive.
- Java 17 is recommended for Android builds.

---

For more details, see the code and comments in the project.
