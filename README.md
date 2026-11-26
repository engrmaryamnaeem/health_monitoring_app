# HealthCare+

**Cloud-Based Health Monitoring System with AI-Assisted Wound Assessment**

Final Year Project — a Flutter mobile application that helps patients record
and track their blood pressure and blood sugar, get a preliminary AI-assisted
assessment of wounds in an emergency, and lets doctors review their patients'
health data remotely.

---

## Table of Contents

1. [Features](#features)
2. [Tech Stack](#tech-stack)
3. [Project Structure](#project-structure)
4. [Database Design](#database-design)
5. [Security](#security)
6. [Getting Started](#getting-started)
7. [Running the App](#running-the-app)
8. [Building a Release APK](#building-a-release-apk)
9. [Troubleshooting](#troubleshooting)
10. [Medical Disclaimer](#medical-disclaimer)

---

## Features

### Authentication & Roles
- Email/password registration and login (Firebase Authentication)
- Two roles: **Patient** and **Doctor**, each with its own dashboard
- Forgot-password email reset
- Role-based navigation — patients never reach doctor screens and vice versa

### Normal Checkup (Patient)
- **Blood Pressure** — capture the BP monitor display with the camera or pick
  a photo from the gallery; systolic, diastolic and pulse are read
  automatically using on-device OCR (Google ML Kit)
- **Blood Sugar** — same flow for glucometer readings (mg/dL)
- Every OCR reading is shown for **review and editing before saving** —
  nothing is saved without the patient confirming it
- **Manual entry** is always available as a fallback
- Instant colour-coded result (Normal / Low / High / Critical) with
  practical suggestions after each reading
- **Health History** — all past readings, tagged as OCR or Manual
- **Health Trends** — line charts of recent BP and sugar readings

### Emergency — AI Wound Assessment (Patient)
- Capture or upload a wound photo
- Image is stored on Cloudinary and analysed by **Google Gemini**
- Returns a plain-language description, basic first-aid guidance, and a
  clear flag when a doctor should be consulted
- Every result is clearly labelled as a preliminary, non-diagnostic
  assessment
- Full assessment history

### Health Reports (Patient)
- Generate a summary report of recent BP and sugar readings
- Readings outside the expected range are highlighted
- Previous reports are saved and listed

### Doctor Dashboard
- List of all registered patients
- Read-only patient details: profile, health records, and wound
  assessment history (with images)
- Abnormal readings are highlighted

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart) |
| State management | Provider |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| Image storage | Cloudinary |
| OCR | Google ML Kit Text Recognition (on-device) |
| AI wound assessment | Google Gemini API |
| Push notifications | Firebase Cloud Messaging |
| Charts | fl_chart |

---

## Project Structure

```
lib/
├── core/
│   ├── constants/       # App constants, API config (api_config.dart is gitignored)
│   ├── theme/           # Colours and app theme
│   └── utils/           # Validators, health status ranges & result dialog
├── models/              # User, HealthRecord, WoundAssessment, HealthReport
├── services/            # Auth, Firestore, Storage (Cloudinary), OCR, Gemini, Notifications
├── providers/           # Provider classes connecting services to the UI
├── navigation/          # Route names + AuthGate (role-based routing)
├── screens/
│   ├── splash/
│   ├── auth/            # Login, Register
│   ├── patient/         # Patient dashboard, Profile
│   ├── normal_checkup/  # BP / Sugar capture, History, Trends
│   ├── emergency/       # Wound upload, Result, History
│   ├── reports/         # Health reports
│   └── doctor/          # Doctor dashboard, Patient details
├── widgets/             # Reusable buttons, text fields, cards, banners
└── main.dart

firestore.rules          # Firestore security rules
storage.rules            # Firebase Storage security rules
```

---

## Database Design

Cloud Firestore collections:

| Collection | Key fields |
|---|---|
| `USERS` | userId, fullName, email, phoneNumber, role, gender, dateOfBirth, createdAt |
| `HEALTH_RECORDS` | recordId, userId, systolic, diastolic, bloodSugar, ocrStatus, recordedAt, remarks |
| `WOUND_ASSESSMENTS` | assessmentId, userId, woundImageUrl, aiResult, firstAidRecommendation, recommendDoctorConsultation, assessmentDate |
| `HEALTH_REPORTS` | reportId, userId, reportTitle, summary, generatedDate |

Passwords are handled only by Firebase Authentication and are never stored
in Firestore.

---

## Security

- **No secrets in this repository.** API keys and project config files are
  gitignored. Only `.example` templates with placeholder values are
  committed — you add your own values locally (see setup below).
- **Firestore rules** (`firestore.rules`):
  - Every request must be authenticated
  - Patients can read and write only their own profile and records
  - Doctors have read-only access to patient data
  - A user cannot change their role after registration
  - Records cannot be reassigned to another user
  - Everything not explicitly allowed is denied
- **Storage rules** (`storage.rules`) limit uploads to the owner's own folder,
  with file size and file type limits.

📄 The full security review is documented in
[`docs/Security_Report.pdf`](docs/Security_Report.pdf).

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.22 or newer (stable channel)
- [Android Studio](https://developer.android.com/studio) with the Android SDK and an emulator (or a physical Android phone)
- [VS Code](https://code.visualstudio.com/) with the Flutter extension (optional, recommended)
- [Git](https://git-scm.com/)
- [Node.js](https://nodejs.org/) (only needed to deploy Firebase rules)
- A [Firebase](https://console.firebase.google.com) project (free Spark plan is enough)
- A [Gemini API key](https://aistudio.google.com/app/apikey)
- A free [Cloudinary](https://cloudinary.com) account

Check your Flutter installation:

```bash
flutter doctor
```

### 1. Clone the repository

```bash
git clone https://github.com/engrmaryamnaeem/health_monitoring_app.git
cd health_monitoring_app
flutter pub get
```

### 2. Set up Firebase

1. Create a project in the [Firebase Console](https://console.firebase.google.com).
2. Add an **Android app** with package name `com.fyp.health_monitoring_app`.
3. Download `google-services.json` and place it at
   `android/app/google-services.json`.
4. Generate `lib/firebase_options.dart` — pick one option:

   **Option A (recommended) — FlutterFire CLI:**
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

   **Option B — manual:** copy the template and fill in the values from
   *Firebase Console → Project Settings → Your apps → SDK setup and configuration*:
   ```bash
   cp lib/firebase_options.dart.example lib/firebase_options.dart
   ```

5. In the Firebase Console, enable:
   - **Authentication → Sign-in method → Email/Password**
   - **Firestore Database** → Create database (production mode)
   - **Cloud Messaging** (enabled by default)

6. Deploy the security rules:
   ```bash
   npm install -g firebase-tools
   firebase login
   cp firebase.json.example firebase.json
   cp .firebaserc.example .firebaserc     # put your Firebase project ID inside
   firebase deploy --only firestore:rules
   ```

### 3. Set up Gemini and Cloudinary

1. Copy the config template:
   ```bash
   cp lib/core/constants/api_config.dart.example lib/core/constants/api_config.dart
   ```
2. Open `lib/core/constants/api_config.dart` and fill in:

   | Field | Where to get it |
   |---|---|
   | `geminiApiKey` | [Google AI Studio](https://aistudio.google.com/app/apikey) |
   | `cloudinaryCloudName` | Cloudinary Dashboard (top of the page) |
   | `cloudinaryUploadPreset` | Cloudinary → Settings → Upload → Add upload preset → Signing mode: **Unsigned** |

3. Recommended hardening:
   - In the Cloudinary upload preset, restrict allowed formats to
     `jpg, png, webp` and set a maximum file size.
   - In [Google Cloud Console](https://console.cloud.google.com/apis/credentials),
     open your Gemini key → **API restrictions** → **Restrict key** → select
     *Generative Language API* only. Leave **Application restrictions** set
     to **None** — the app calls Gemini over plain HTTP, so an *Android apps*
     restriction would block its requests.
   - Optionally, set a daily request limit under
     *APIs & Services → Generative Language API → Quotas*.

> `api_config.dart`, `firebase_options.dart`, `google-services.json`,
> `firebase.json` and `.firebaserc` are all gitignored, so your keys stay on
> your machine.

---

## Running the App

Start an emulator (or connect a phone with USB debugging enabled), then:

```bash
flutter devices      # confirm a device is detected
flutter run
```

**To try both roles:**
1. Register one account as **Patient** and record a few BP / sugar readings.
2. Log out and register a second account as **Doctor**.
3. The doctor dashboard lists the patient — tap them to view their records.

Sample images of BP monitor / glucometer displays are useful for testing the
OCR — make sure the digits are sharp and well lit.

### Run tests and static analysis

```bash
flutter analyze
flutter test
```

---

## Building a Release APK

```bash
flutter build apk --release
```

The APK is created at:

```
build/app/outputs/flutter-apk/app-release.apk
```

It can be installed directly on any Android phone (enable *Install unknown
apps* for the app you use to open it).

> The release build is currently signed with the debug key for easy testing.
> Before publishing to the Play Store, create your own signing key — see the
> [Flutter docs](https://docs.flutter.dev/deployment/android#signing-the-app).

---

## Troubleshooting

| Problem | Solution |
|---|---|
| **"Firebase is not configured"** screen on launch | `lib/firebase_options.dart` or `android/app/google-services.json` is missing or has placeholder values — repeat step 2. |
| **"Gemini API key is not configured"** | Fill in `lib/core/constants/api_config.dart` — see step 3. |
| **"Could not upload the wound image"** | Check `cloudinaryCloudName` / `cloudinaryUploadPreset` and that the preset is **Unsigned**. |
| History / reports don't load, and the debug console shows **"The query requires an index"** | Click the link in the error message — it opens the Firebase Console and creates the required Firestore index automatically. Wait a minute and reload. |
| **Permission denied** errors from Firestore | Make sure the rules are deployed (step 2.6) and you are logged in. |
| OCR doesn't detect a reading | Use good lighting, avoid glare, hold the phone straight, and make the digits fill most of the frame. Manual entry is always available. |
| Doctor sees no patients | At least one account must be registered with the **Patient** role. |
| iOS build fails: no `Runner.xcodeproj` | On a Mac with Xcode, run `flutter create . --platforms=ios` once to generate the iOS project files. |
| Gradle build errors | Run `flutter clean`, then `flutter pub get`, then `flutter run` again. |

---

## Medical Disclaimer

HealthCare+ is an academic project. The AI wound assessment and the reading
classifications are **preliminary and informational only — they are not a
medical diagnosis**. The reference ranges used are general guidelines, not
personalised medical thresholds. Always consult a qualified healthcare
professional for medical concerns, and contact local emergency services in
a life-threatening situation.
