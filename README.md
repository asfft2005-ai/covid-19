# COVID-19

A Flutter app for COVID-19 awareness and relief. It has a three-page onboarding,
Firebase email/password sign up, login and sign out, a home screen with symptoms,
prevention tips, live worldwide case totals, help-line numbers and information
pages for X-Ray scans and plasma donation.

## Requirements

- Flutter 3.50 or newer (Dart 3.14 or newer)
- An Android device or emulator with Android SDK 24 or newer
- A Firebase project with Email/Password sign-in enabled

## Setup

1. Install Flutter and run `flutter doctor`.
2. Get the packages:

   ```bash
   flutter pub get
   ```

3. Firebase: `android/app/google-services.json` must belong to the Firebase
   project that owns the Android app with the current application ID. If the app
   name or ID changes, create the matching Android app in Firebase and download
   a new `google-services.json`.
4. Run the app:

   ```bash
   flutter run
   ```

## Checks

```bash
flutter analyze
flutter test
```

The tests cover form validation, number formatting, the worldwide cases service,
authentication error messages, onboarding, login and sign up validation, home
screen states and the feature screens. Real Firebase login, sign up and sign out
need a device or emulator and a configured Firebase project.

## Release signing

Release builds read signing details from `android/key.properties`. Copy
`android/key.properties.example` to `android/key.properties`, fill in your
keystore values and create the keystore with `keytool` if needed.
`android/key.properties` and keystore files are ignored by Git. If the file is
missing, release builds use debug signing so local testing still works.

Then build:

```bash
flutter build apk --release
flutter build appbundle --release
```

## Firebase

- Project: `covid19-93065`
- Android application ID: `com.fight.covid19.fapp`
- Only Android is configured. iOS has no `GoogleService-Info.plist` yet.
- Native Firebase Analytics is not used by the app.

## Known open items

- The Android app label is `Covid-19` (in
  `android/app/src/main/res/values/strings.xml`). The application ID is
  `com.fight.covid19.fapp` and the Android namespace stays
  `com.example.test123`.
- No release keystore exists yet, so release builds use the debug signing key.
  Add `android/key.properties` before publishing to Google Play.
- Live worldwide cases come from the public `disease.sh` API. If the API is
  unreachable, the home screen shows an error with a retry button.
- Help-line numbers are Indian national numbers (1075, 102, 108). Confirm the
  numbers for your release region before publishing.

## Project layout

- `lib/welcome_screen/` onboarding
- `lib/loginPage/` login and sign up screen and button
- `lib/screens/homepage/` home screen
- `lib/screens/info/` X-Ray and plasma information screen
- `lib/services/` Firebase authentication and live cases services
- `lib/data/` static symptoms, prevention tips and helpline numbers
- `lib/utils/` form validators and number formatting
- `test/` unit and widget tests
