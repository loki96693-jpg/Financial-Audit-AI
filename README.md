# Cloud Web + Android Starter

A free-first Flutter starter for a responsive website and Android application.

## Stack
- Flutter (Dart): shared web and Android UI
- GitHub: source control
- GitHub Actions: automated build and test
- SQLite can be added for local/offline data; a hosted database is not included because truly free hosting is not guaranteed.

## Build outputs
Every push to `main` runs the workflow in `.github/workflows/flutter-ci.yml`:
- Flutter Web build
- Android release APK build
- Uploads both outputs as GitHub Actions artifacts

## Open the artifacts
GitHub repository → Actions → latest successful workflow → Artifacts.

## Local development
Install Flutter SDK, then run:
```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
flutter build apk --release
```

## Website publishing
GitHub Pages on GitHub Free requires a public repository. This repository is currently private, so the workflow builds the website and stores it as an artifact without changing repository visibility. To publish publicly, review the source for secrets first, then change repository visibility and enable Pages.
