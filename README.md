# RealDoc - AI Health Assistant Flutter App

A comprehensive Flutter mobile application that replicates all functionality from the health-assistant web app, including AI-powered health analysis, authentication, health facilities finder, malaria detection, and more.

## 🎓 Research context

RealDoc is the mobile companion to [HealthyDoc](https://github.com/tilahungoito/healthydoc), part of my graduation research on applied AI for health in Ethiopia, built over two semesters. It brings symptom analysis, the AI doctor, a facility finder and image-based detection to a phone, in **English, Amharic and Tigrinya**. A sibling project, [Nourish Ethiopia AI](https://github.com/tilahungoito/nourish-ethiopia-ai), applies the same approach to child nutrition.

**Why a mobile client.** Most users reach the internet on phones, often on weak connections. The app keeps the same backend and models as the web app, so there is a single source of truth for AI behaviour and health records.

**Scope and limits.** The image-detection models rely on the same backend as HealthyDoc, and accuracy figures for them are not reported in these repositories. Outputs are decision support for triage and education. This is a research prototype and not a medical device. It does not replace a clinician.

## Features

- 🔐 **Authentication**: Better Auth integration with email/password and Google Sign-In
- 🤖 **AI Health Analysis**: Symptom analysis powered by Groq AI
- 👨‍⚕️ **AI Doctor**: Interactive consultation with AI doctor
- 🏥 **Health Facilities**: Find nearby hospitals, clinics, and pharmacies using OpenStreetMap
- 🦟 **Malaria Detection**: Image-based malaria detection using Python ML service
- 📊 **Health History**: Track and analyze your health records over time
- 🔍 **Body Scanner**: AI-powered body scan analysis
- 🌍 **Multi-language**: Support for English, Amharic, and Tigrinya
- ⚙️ **Settings**: Customizable app settings and preferences

## Prerequisites

- Flutter SDK 3.9.2 or higher
- Dart SDK 3.9.2 or higher
- Android Studio / Xcode (for mobile development)
- Node.js backend running (health-assistant web app)
- Python service running (for malaria detection)

## Setup Instructions

### 1. Install Dependencies

```bash
cd realDoc
flutter pub get
```

### 2. Generate Model Files

The app uses JSON serialization. Generate the model files:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3. Configure API Endpoints

Update `lib/config/app_config.dart` with your backend URLs:

```dart
static const String baseUrl = 'http://your-backend-url:3000';
static const String pythonServiceUrl = 'http://your-python-service:5007';
```

### 4. Android Configuration

For Google Sign-In on Android, add your Google OAuth client ID to `android/app/build.gradle`:

```gradle
defaultConfig {
    // ... other config
    resValue "string", "google_client_id", "YOUR_GOOGLE_CLIENT_ID"
}
```

Also update `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest>
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    <uses-permission android:name="android.permission.CAMERA"/>
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
    <!-- ... -->
</manifest>
```

### 5. iOS Configuration

For iOS, update `ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to find nearby health facilities</string>
<key>NSCameraUsageDescription</key>
<string>We need camera access to capture images for malaria detection</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>We need photo library access to select images for malaria detection</string>
```

### 6. Run the App

```bash
flutter run
```

## Project Structure

```
realDoc/
├── lib/
│   ├── config/
│   │   └── app_config.dart          # App configuration and API endpoints
│   ├── models/
│   │   ├── user.dart                # User model
│   │   ├── health_record.dart       # Health record model
│   │   ├── health_analysis.dart     # Health analysis model
│   │   ├── facility.dart            # Health facility model
│   │   └── settings.dart            # Settings model
│   ├── services/
│   │   ├── auth_service.dart        # Authentication service
│   │   ├── health_service.dart       # Health analysis service
│   │   ├── ai_doctor_service.dart   # AI doctor service
│   │   ├── facilities_service.dart   # Facilities search service
│   │   ├── malaria_service.dart     # Malaria detection service
│   │   └── health_history_service.dart # Health history service
│   ├── providers/
│   │   ├── auth_provider.dart       # Auth state management
│   │   ├── language_provider.dart   # Language state management
│   │   └── health_provider.dart     # Health state management
│   ├── screens/
│   │   ├── auth/                    # Authentication screens
│   │   ├── dashboard/                # Dashboard screen
│   │   ├── health/                  # Health analysis & history
│   │   ├── ai_doctor/                # AI doctor consultation
│   │   ├── facilities/               # Health facilities finder
│   │   ├── scanner/                 # Body scanner
│   │   ├── malaria/                 # Malaria detection
│   │   ├── settings/                # Settings screen
│   │   └── about/                   # About screen
│   └── main.dart                    # App entry point
├── pubspec.yaml                     # Dependencies
└── README.md                        # This file
```

## API Integration

The app connects to the Next.js backend API endpoints:

- `/api/auth/*` - Authentication endpoints
- `/api/analyze` - Health symptom analysis
- `/api/health-history` - Health records management
- `/api/scan` - Body scan analysis
- `/api/ai-doctor/*` - AI doctor consultation
- `/api/malaria-predict` - Malaria detection (proxies to Python service)

## Python Service Integration

The malaria detection feature requires the Python Flask service to be running:

```bash
cd python-service
python app.py
```

The service should be accessible at `http://localhost:5007`.

## Features in Detail

### Authentication
- Email/password sign up and sign in
- Google OAuth sign in
- Session management with Better Auth
- Secure token storage

### Health Analysis
- Symptom input with age, gender, and conditions
- AI-powered analysis with possible conditions
- Urgency level assessment
- Recommended actions and home care advice

### AI Doctor
- Start consultation session
- Real-time chat with AI doctor
- Multi-language support
- Medical consultation context

### Health Facilities
- GPS location detection
- Nearby facilities search using Overpass API
- Interactive map with markers
- Distance calculation and sorting

### Malaria Detection
- Image capture from camera or gallery
- Python ML model integration
- Confidence scoring
- Recommendations based on results

### Health History
- View all health records
- AI-powered pattern analysis
- Record deletion
- Timeline visualization

## Troubleshooting

### Build Errors
- Run `flutter clean` and `flutter pub get`
- Ensure all model files are generated: `flutter pub run build_runner build`

### API Connection Issues
- Verify backend is running
- Check `app_config.dart` for correct URLs
- Ensure network permissions are granted

### Location Services
- Grant location permissions in device settings
- Check Android/iOS permission configurations

### Google Sign-In
- Verify Google OAuth client ID is configured
- Check SHA-1 fingerprint for Android
- Ensure redirect URIs are configured in Google Console

## License

This project is part of the AI Health Assistant application.
