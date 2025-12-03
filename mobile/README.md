# AI Personal Finance Copilot - Flutter Mobile App

Flutter mobile application for the AI Personal Finance Copilot.

## Features

- **Authentication**: Secure login and signup with JWT tokens
- **Transaction Management**: View, filter, and categorize transactions
- **AI Insights**: Get intelligent insights and answer queries
- **Budget Tracking**: Set and track budgets with visual progress
- **Analytics**: Beautiful charts and spending predictions
- **Dark Theme**: Premium dark theme with gold accents

## Tech Stack

- Flutter 3.x
- Riverpod (State Management)
- Syncfusion Charts
- Dio (HTTP Client)
- Isar (Local Storage)
- Local Auth (Biometrics)

## Setup

### Prerequisites

- Flutter SDK 3.0.0 or higher
- Dart SDK 3.0.0 or higher
- Android Studio / Xcode for mobile development

### Installation

1. Navigate to mobile directory:
```bash
cd mobile
```

2. Install dependencies:
```bash
flutter pub get
```

3. Generate code (for JSON serialization, etc.):
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. Update API base URL in `lib/data/remote/dio_client.dart`:
```dart
baseUrl: 'http://your-backend-url:8000',
```

5. Run the app:
```bash
flutter run
```

## Project Structure

```
lib/
├── presentation/
│   ├── screens/          # All app screens
│   ├── widgets/          # Reusable widgets
│   ├── theme/            # App theme configuration
│   └── routes/           # Navigation routes
├── application/
│   └── providers/        # Riverpod providers
├── domain/
│   └── entities/        # Domain models
└── data/
    ├── models/           # Data models (JSON serializable)
    ├── remote/           # API client
    └── local/            # Local storage
```

## Screens

- **Splash**: Initial loading screen
- **Onboarding**: First-time user introduction
- **Login/Signup**: Authentication screens
- **Dashboard**: Overview with charts and quick insights
- **Transactions**: List of all transactions with filters
- **Budgets**: Budget management and tracking
- **Insights**: AI-powered insights and chat interface
- **Analytics**: Detailed charts and predictions
- **Settings**: App configuration and account management

## Building for Production

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

## Notes

- The app uses a clean architecture pattern
- State management is handled by Riverpod
- All API calls are made through the ApiClient
- Local storage uses Isar for offline support
- Charts are implemented using Syncfusion Flutter Charts

