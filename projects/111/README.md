# Hostel Food Face Recognition & Offline Attendance

Flutter application for hostel meal attendance on Android and Windows. The current source includes a MobileFaceNet TFLite model, face-embedding code, camera UI, local database code, and FastAPI client calls. This archive is a source recovery from an upload whose ZIP entries had lost their original directory paths; verify the reconstructed paths and run the checks below before using it as a replacement for your original project.

## Current implementation status

- Flutter/Dart application source is present.
- MobileFaceNet model is included at `assets/models/mobilefacenet.tflite`.
- The source uses Google ML Kit imports and has a LiteRT-based embedding service. Windows face detection is not confirmed.
- The code references Hive as well as Drift/SQLite. Storage has not yet been consolidated, and no automatic offline outbox is confirmed.
- `ApiService` currently contains a local PC IP address for Android and localhost for Windows. This is development configuration, not a production cloud endpoint.
- The uploaded ZIP did not contain a FastAPI backend source tree. Backend deployment and server-side synchronization therefore cannot be verified from this archive.
- OpenCV has **not** been integrated by this README or dependency declaration. Cross-platform OpenCV must be implemented and tested before claiming it works.

## Target architecture

1. Flutter/Dart UI for Android and Windows.
2. Platform-specific camera adapters behind a shared interface.
3. OpenCV for shared image preprocessing where a verified Android/Windows native integration is available.
4. A validated face detector plus MobileFaceNet (or a formally validated replacement) for embeddings. OpenCV alone is not the recognition model.
5. SQLite/Drift as the target primary local store, after safely migrating any existing Hive data.
6. A durable local attendance outbox with unique event IDs and idempotent server ingestion.
7. FastAPI + PostgreSQL deployed independently in the cloud, with HTTPS, authentication, migrations, backups, and monitoring.

## Prerequisites

- A compatible Flutter stable SDK and Dart SDK satisfying `pubspec.yaml`.
- Android SDK and Windows desktop build tools for the platform being built.
- A camera for live verification.
- Backend configuration for API features. Never commit credentials or production student data.

## Setup

```powershell
flutter doctor -v
flutter pub get
dart format lib test
flutter analyze
flutter test
```

Run Android:

```powershell
flutter devices
flutter run -d <android-device-id>
```

Run Windows from a Windows machine with Visual Studio C++ desktop workload installed:

```powershell
flutter run -d windows
```

Build release artifacts only after the corresponding platform has been tested:

```powershell
flutter build apk --release
flutter build windows --release
```

## Configuration and safety

- Move API base URL to environment/build configuration; do not hard-code a private PC IP for production.
- Use HTTPS in production.
- Never store passwords in source control or include `.env` secrets in the ZIP.
- Face embeddings and face images are sensitive biometric data. Minimize retention, restrict access, and document consent/deletion.
- Back up local databases before schema changes. Do not delete Hive data until migration is verified.
- Recognition thresholds must be calibrated against representative validation data. The existing value is not a universal guarantee.

## Planned engineering sequence

1. Audit imports, dependency support, camera flow, model tensor metadata, and local database usage.
2. Repair Windows frame processing and prove face detection on both platforms.
3. Select and test one cross-platform inference runtime.
4. Consolidate local persistence with migrations and an offline outbox.
5. Implement idempotent sync and recoverable failure states.
6. Audit/build the FastAPI backend and deploy it independently of the Windows PC.
7. Add authentication/authorization, reports, backups, observability, and test coverage.
8. Test offline/restart/reconnect cases and clean debug/release builds on Android and Windows.

## Important note about this recovered archive

The uploaded ZIP had flattened file paths (for example, Dart files and platform files appeared at the archive root). This version restores likely paths using import statements and standard Flutter layout. It is a recovery workspace, not a verified replacement for the original project. Compare it with your original folder before copying anything back. Native platform configuration may need to be recovered from the original folder if any files were missing.
