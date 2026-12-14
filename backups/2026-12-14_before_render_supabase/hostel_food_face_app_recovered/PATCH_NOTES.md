# Patch notes

Updated source files:

- `lib/main.dart` — cross-platform detector for enrollment and platform-aware camera permission startup.
- `lib/verification_screen.dart` — cross-platform detector for live verification and bounding-box drawing using the new face bounding-box API.
- `lib/services/api_service.dart` — optional `HOSTEL_API_URL` build-time override.
- `pubspec.yaml` — removed direct Google ML Kit dependency; retained `face_detection_tflite` and `camera_desktop`.
- `android/app/build.gradle.kts` — Android minimum SDK set to 26.
- `android/app/src/main/AndroidManifest.xml` — internet and camera permissions plus optional camera feature declarations.
- `test/widget_test.dart` — app home-screen smoke test.

Read `PROJECT_UPDATE_GUIDE.md` before running the updated project.
