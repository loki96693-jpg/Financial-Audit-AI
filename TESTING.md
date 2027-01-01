# Financial Audit AI — Verification Plan

## Automated checks

The feature branch runs these checks in GitHub Actions:

1. `flutter analyze --no-fatal-infos` — static analysis and lint checks.
2. `flutter test` — parser, audit-engine, document extraction, and widget regression tests.
3. Android Emulator integration test — verifies the Flutter app launches and renders the dashboard on API 34.
4. Maestro CLI 2.14.0 smoke flow — installs and launches the debug APK, navigates to Documents, Audit, and Reports, and asserts the expected screen labels.
5. Security workflows — dependency and repository filesystem checks.
6. Release APK build — confirms the Android release variant compiles and is archived by CI.

## Manual Android device acceptance checklist

Run this checklist on a physical Android device before calling a release ready:

- [ ] Install the APK and launch it without a crash.
- [ ] Navigate through Overview, Audit, Documents, Reports, and Settings.
- [ ] Import one sample file of each supported type: PDF, XLSX, CSV, DOCX, TXT, JSON, XML, JPG, and PNG.
- [ ] Run automatic audit and confirm every file is reported as audited, flagged, or unreadable; unreadable/incomplete files must never be reported as passed.
- [ ] Compare extracted amounts against the source documents and verify reconciliation findings.
- [ ] Test malformed, empty, incomplete, and unusually large files.
- [ ] Test Android file-picker cancellation and permission behavior.
- [ ] Test update discovery and APK installation using a release signed with the same certificate as the installed app.

## Known verification limits

- Emulator tests are not a substitute for testing on multiple physical Android devices.
- The current OCR recognizer is Latin-focused; Thai OCR accuracy is not validated.
- Scanned/image-only PDFs do not yet have a dedicated OCR fallback.
- The current document extraction is label-and-amount based, not a full accounting-document understanding engine. It must not be treated as an audit opinion.
- In-app update installation cannot be considered production-ready until release signing continuity is configured and tested.

## Recommended external tools

- [Maestro](https://maestro.dev/) for black-box UI automation on Android emulators and physical Android devices.
- [Android Studio Emulator](https://developer.android.com/studio/run/emulator) for repeatable API/device testing.
- [Firebase Test Lab](https://firebase.google.com/docs/test-lab) for additional device-matrix testing when a Firebase project and quota are available.
