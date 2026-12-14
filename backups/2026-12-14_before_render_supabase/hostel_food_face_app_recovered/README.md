# Hostel Food Face App — targeted repair patch

## What this patch changes
- `lib/database_test_screen.dart`: fixes the relative import to `database/app_database.dart` for the root-level copy of the database test screen.

This patch does not replace the app's face-recognition engine or guarantee that Windows camera support is complete. The errors reported for `Colors`, `Rect`, `Face`, `package:flutter/material.dart`, and `package:flutter_test/flutter_test.dart` strongly indicate that analysis included folders that are not independently resolved Flutter projects or that package resolution was not completed in the project being analyzed.

## Apply safely
1. Back up `C:\develop\projects\hostel_food_face_app_recovered`.
2. Extract this patch into a temporary folder.
3. Copy `lib\database_test_screen.dart` from the patch over the same file in the project. Do not copy it into `lib\database\`.
4. Open a NEW PowerShell window and run these commands exactly:

```powershell
Set-Location 'C:\develop\projects\hostel_food_face_app_recovered'
Get-Location
Test-Path .\pubspec.yaml
Test-Path .\lib\main.dart
flutter pub get
flutter analyze lib test
flutter test
```

`Test-Path` should return `True` for both files. If `flutter pub get` fails, fix that first and do not interpret the subsequent package-import errors as code errors.

## Important
- Do not run `dart analyze` or `flutter analyze` from `C:\develop\projects` because it contains multiple project copies and backup folders. Analyze one Flutter project at a time.
- Run `dart run build_runner build --delete-conflicting-outputs` only if generated Drift files need regeneration; this can overwrite generated output, so retain the backup.
- If `flutter analyze lib test` still fails, send the FIRST 30–50 lines of output and the full output from `flutter pub get`.
