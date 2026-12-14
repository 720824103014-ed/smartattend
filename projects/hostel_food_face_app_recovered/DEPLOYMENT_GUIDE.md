# Deployment & Operations Guide
## Hostel Food Management & Face Recognition Attendance System
### Windows Desktop Admin + Android Mobile Warden

---

## 1. System Overview
The platform provides two strictly separated application experiences:
1. **Windows Desktop Admin Suite**:
   * Student face enrollment with live desktop camera validation.
   * Student database management (search, filter, edit, activate/deactivate).
   * Real-time attendance monitoring across Breakfast, Lunch, Snacks, and Dinner.
   * Campus consumption comparison (HIT vs HICET).
   * Hostel consumption comparison (Hostels A–E).
   * One-click download for 19 Excel reports, including the Master Consolidated Workbook.
   * Warden accounts management and system audit logging.
2. **Android Mobile Warden Suite**:
   * Offline-first meal verification designed for physical mobile devices.
   * Automatic synchronization of registered students and 192-d face templates from central database.
   * Real-time MobileFaceNet face detection and recognition.
   * Explicit attendance confirmation step.
   * Offline queuing with automatic background retry and idempotent sync when online.
   * Proactive duplicate meal prevention.
   * Zero enrollment or administrative interfaces.

---

## 2. Network Configuration for Physical Android Devices
A physical Android smartphone on Wi-Fi cannot connect to the PC's `localhost` or `127.0.0.1`.

1. Find your host PC's Wi-Fi / LAN IP address:
   ```powershell
   ipconfig
   # Look for "IPv4 Address", e.g., 192.168.1.50
   ```
2. Ensure Windows Firewall permits incoming TCP connections on port 8000:
   ```powershell
   New-NetFirewallRule -DisplayName "Hostel Food Backend 8000" -Direction Inbound -LocalPort 8000 -Protocol TCP -Action Allow
   ```
3. Start the FastAPI backend listening on all network interfaces:
   ```powershell
   cd C:\develop\projects\hostel_food_face_backend
   .\.venv\Scripts\uvicorn.exe main:app --host 0.0.0.0 --port 8000
   ```
4. Build or launch the Flutter application with the host PC IP:
   ```powershell
   flutter run -d <android-device-id> --dart-define=HOSTEL_API_URL=http://<YOUR_PC_IP>:8000
   ```

---

## 3. Building Release Binaries

### Windows Desktop Executable
```powershell
cd C:\develop\projects\hostel_food_face_app_recovered
flutter build windows
```
* Output binary: `build\windows\x64\runner\Release\hostel_food_face_app.exe`
* Distribute the contents of `build\windows\x64\runner\Release/` to the college administration desktop.

### Android Mobile APK
```powershell
cd C:\develop\projects\hostel_food_face_app_recovered
flutter build apk --release --dart-define=HOSTEL_API_URL=http://<YOUR_PC_IP>:8000
```
* Output APK: `build\app\outputs\flutter-apk\app-release.apk`
* Install on warden smartphones / tablets via USB or MDM.

---

## 4. Database Backup and Recovery

### Backup PostgreSQL Database
```powershell
$env:PGPASSWORD="Alter@2006"
& "C:\Program Files\PostgreSQL\18\bin\pg_dump.exe" -U hostel_app -h 127.0.0.1 -d hostel_attendance -F c -b -v -f "C:\develop\backups\hostel_attendance_backup.dump"
```

### Restore Database
```powershell
$env:PGPASSWORD="Alter@2006"
& "C:\Program Files\PostgreSQL\18\bin\pg_restore.exe" -U hostel_app -h 127.0.0.1 -d hostel_attendance -v "C:\develop\backups\hostel_attendance_backup.dump"
```
