# CampusCare

Flutter Android application based on the supplied CampusCare Figma design.

## Open and run

1. Open the `campuscare1` folder in Android Studio.
2. Let Android Studio finish loading the Flutter and Gradle project.
3. Select an Android emulator or connected Android device.
4. Run the `lib/main.dart` configuration, or use a terminal in this folder:

   ```sh
   flutter pub get
   flutter run
   ```

## Included flows

- Portal selection for students, administrators, and maintenance staff.
- Student login preview, registration, password recovery, dashboard, report list, report submission, report details, notifications, and profile.
- Administrator dashboard, searchable and filterable report list, report details, staff assignment, status changes, maintenance history, and profile.
- Staff work dashboard, assigned work list, work details, status update, notifications, and profile.
- Sample reports are shared across the three portals so assignments and status changes can be explored.

## Preview behavior

Authentication, account edits, report data, and notifications are local examples. No campus backend or real authentication service is connected. The report attachment area demonstrates its selected state but does not open a device photo picker. The report detail screen uses a neutral image placeholder rather than the Figma sample photo.
