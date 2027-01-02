# Financial Audit AI — Verification Plan

## Automated checks

The feature branch runs these checks in GitHub Actions:

1. `flutter analyze --no-fatal-infos` — static analysis and lint checks.
2. `flutter test` — parser, audit-engine, document extraction, widget regression, and a 10,000-row CSV stress benchmark. The benchmark logs elapsed time without a hardware-dependent pass/fail threshold. Run this branch through the Android CI workflow before release.
3. Android Emulator integration test — verifies the Flutter app launches and renders the dashboard on API 34.
4. Maestro CLI 2.14.0 smoke flow — installs and launches the debug APK, navigates to Documents, Audit, and Reports, and asserts the expected screen labels.
5. Security workflows — dependency and repository filesystem checks.
6. Release APK build — confirms the Android release variant compiles and is archived by CI.

## Performance profiling

CPU-heavy CSV, XLSX, PDF, DOCX, JSON, XML, and TXT decoding is dispatched to a worker isolate to avoid blocking Flutter's UI isolate. Image OCR remains on the main isolate because ML Kit uses platform channels. Use Flutter DevTools and Android Studio Profiler against a profile build; debug-mode timings are not representative.

1. Build and install a profile APK: `flutter build apk --profile`.
2. Run the app on a physical Android device and connect Flutter DevTools.
3. Record startup and navigation frame timings in the Performance view; inspect jank and slow frames.
4. Use the Memory view / Android Studio Profiler to observe heap growth while importing and auditing a representative large document set.
5. Record CPU and memory during repeated import, audit, navigation, and report-view operations. Compare the same device and dataset between builds.

Performance acceptance targets for the next optimization pass (targets, not measured results):
- No crash, ANR, or unbounded memory growth during repeated workflows.
- No sustained UI-thread work during file parsing; move expensive parsing/OCR off the UI isolate if profiling shows frame stalls.
- Keep interaction frame times near 16 ms on 60 Hz devices; investigate repeated frames above 32 ms.
- Report APK size, cold-start time, peak memory, and p50/p95 frame time with device model and Android version.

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
- Emulator smoke tests currently use screen-relative taps for bottom navigation; verify accessibility labels on physical devices separately.
- The OCR recognizer is Latin-focused; Thai OCR accuracy is not validated.
- Scanned/image-only PDFs do not yet have a dedicated OCR fallback.
- Document extraction is label-and-amount based, not a full accounting-document understanding engine. It must not be treated as an audit opinion.
- In-app update installation cannot be considered production-ready until release signing continuity is configured and tested.

## Recommended external tools

- [Flutter DevTools](https://docs.flutter.dev/tools/devtools) for frame, CPU, memory, and network profiling.
- [Android Studio Profiler](https://developer.android.com/studio/profile) for Android CPU, memory, and energy profiling.
- [Maestro](https://maestro.dev/) for black-box UI automation on Android emulators and physical Android devices.
- [Android Studio Emulator](https://developer.android.com/studio/run/emulator) for repeatable API/device testing.
- [Firebase Test Lab](https://firebase.google.com/docs/test-lab) for additional device-matrix testing when a Firebase project and quota are available.
