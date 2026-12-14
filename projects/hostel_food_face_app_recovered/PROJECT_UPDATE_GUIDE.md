# Hostel Food Face App — Update Guide

## What changed in this update

- Replaced Google ML Kit face detection calls with `face_detection_tflite`, an offline detector that supports Windows and Android, and which is already included in this project's dependency set.
- Updated both student enrollment and meal verification camera streams to use the same detector API.
- Prevented the app's startup from requesting Android/iOS camera permission on Windows. Windows camera access is handled by the desktop camera plugin.
- Added Android camera permission declarations and set Android `minSdk` to 26 for the LiteRT-based face detector.
- Made the backend URL overridable using `--dart-define=HOSTEL_API_URL=...` instead of requiring source edits whenever the PC's IP changes.
- Replaced the old counter-template widget test with a home-screen smoke test.

## Requirements

- Flutter/Dart new enough for the current dependencies (the `face_detection_tflite` 6.x line requires Dart 3.10 / Flutter 3.38 or newer).
- Android: API level 26 or newer.
- Windows: Visual Studio with **Desktop development with C++** installed; Windows camera access must be enabled in Windows Privacy settings.
- For Windows camera streaming, keep `camera_desktop` in `pubspec.yaml`.

## Apply / regenerate dependencies

Open PowerShell in the project root:

```powershell
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

If `build_runner` reports no builders or generated-code issues, copy the complete error output before changing the database files manually.

## Run on Windows

```powershell
flutter run -d windows
```

The camera detector is now cross-platform. The first Windows build may take longer because native dependencies are prepared. Ensure a webcam is connected and allowed by Windows privacy settings.

## Run on Android

List device IDs:

```powershell
flutter devices
```

For a physical phone, replace `192.168.1.10` with the PC's current Wi-Fi IPv4 address and ensure the backend server listens on `0.0.0.0:8000` (not only `127.0.0.1`):

```powershell
flutter run -d YOUR_DEVICE_ID --dart-define=HOSTEL_API_URL=http://192.168.1.10:8000
```

For an Android emulator, use:

```powershell
flutter run -d emulator-5554 --dart-define=HOSTEL_API_URL=http://10.0.2.2:8000
```

The URL must be reachable from the device, and the server firewall must allow the port. Do not expose the development API to public networks.

## Important behavior and validation

- Face detection runs offline on the device. Backend login, student registration, and attendance still require the configured API to be reachable.
- Existing student records and face embeddings are not deleted by this update. Back up local data before changing databases or re-enrolling students.
- The current embedding service still uses the existing `assets/models/mobilefacenet.tflite` pipeline and its existing matching threshold. Detection being cross-platform does not itself prove recognition accuracy. Test with several enrolled students and different lighting/angles before using this for real attendance.
- The app must be tested on both a real Windows webcam and the target Android phone. This update was inspected and edited from the uploaded source archive, but a Windows/Android build could not be executed in this environment.
