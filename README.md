# Financial Audit AI 2.3 — Android APK

Financial Audit AI is now focused on the Android APK only. The website build and React web CI have been retired.

## Android app

- Flutter-based Android application
- No login screen
- APK build and automated tests run in GitHub Actions
- In-app **ตรวจสอบอัปเดต** checks the latest GitHub Release
- When a newer APK is published, the app opens its download page so the user can download and install the update

## Build locally

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

APK output:

`build/app/outputs/flutter-apk/app-release.apk`

## Automated APK build

Open the [Android APK CI workflow](../../actions/workflows/flutter-ci.yml). Download the APK artifact from a successful run.

## Publish an update

1. Update the `version:` value in `pubspec.yaml` (for example, `2.0.1+2`).
2. Commit the change to the release branch.
3. Create and push a version tag matching the app version, for example:

```bash
git tag v2.0.1
git push origin v2.0.1
```

4. GitHub Actions builds the release APK and attaches it to GitHub Releases.
5. In the installed app, open Settings and tap **ตรวจสอบอัปเดต**.

The update checker compares the installed app version with the latest GitHub Release and looks for an APK asset. The app does not silently install updates: Android requires the user to approve installation. Depending on Android settings, the user may need to allow installing unknown apps for the browser or file manager used to open the APK.

## Version 2.3.0 — document intake foundation

- Added multi-file selection from Android storage for PDF, XLSX, XLS, CSV, JPG, JPEG and PNG.
- Displays selected file names and sizes, with per-file removal and clear-list actions.
- File selection is local and does not upload or persist documents; parsing, OCR and automatic extraction are not yet implemented.

## Version 2.2.0 — update-check and audit stability

- Added semantic version comparison for update tags, including prerelease ordering.
- Displays release notes from GitHub Releases in the app before the user opens the APK download.
- Added unit tests for numeric, prerelease, build-metadata and malformed version strings.

## Version 2.1.0 — offline audit workflow

- Added on-device rule checks for the balance sheet, income statement, cash flow statement and changes in equity.
- Added a required-document checklist and expected-versus-actual exception details.
- Added automated unit and widget tests for the offline audit flow.
- This version uses manually entered totals. PDF/XLSX/image ingestion, OCR, automatic ledger extraction, report export and AI chat are not yet connected to the Android app.

## Backend and audit engine

The repository retains the FastAPI audit engine and its automated tests as supporting components for future Android integration. The current Flutter screens are still an early milestone; not all document import, OCR, audit, and report functions are connected to the backend yet.

## License

Original project code is licensed under MIT. Third-party packages and future integrated repositories retain their own licenses. See [docs/OPEN_SOURCE_LICENSES.md](docs/OPEN_SOURCE_LICENSES.md).
