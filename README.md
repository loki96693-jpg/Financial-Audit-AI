# Financial Audit AI 2.0

Free-first, open-source financial audit platform for Android, Web and Windows.

## Repository layout

- `lib/` — Flutter client for Android and desktop
- `web-react/` — React + Vite web client
- `backend/` — FastAPI audit API and deterministic rule engine
- `.github/workflows/` — Flutter, backend and React build/test workflows
- `docs/` — architecture and open-source license register

## Current implementation

- Responsive Flutter dashboard shell
- React web dashboard with API health status
- FastAPI health endpoint
- Financial statement consistency rules: balance sheet, income statement, cash flow and changes in equity
- Ledger debit/credit balancing and duplicate transaction reference detection
- Required financial statement completeness check
- CSV preview endpoint (10 MB limit)
- Automated backend tests and CI workflow

## Run the API

```bash
cd backend
python -m venv .venv
# Windows: .venv\\Scripts\\activate
# macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

API docs: http://localhost:8000/docs

## Run the web client

```bash
cd web-react
npm install
npm run dev
```

Set `VITE_API_BASE_URL` to the deployed API URL when it is not running on localhost.

## Run the Flutter client

```bash
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --release
```

## Build artifacts

GitHub Actions builds Flutter Web/APK, tests the FastAPI backend and builds the React client. Open the repository's Actions tab and download artifacts from a successful workflow run.

## Important status

This is the first development milestone, not a production-ready audit platform. PDF/XLSX extraction, image OCR, database persistence, authentication, cross-document evidence mapping, Windows packaging, AI-assisted Q&A and signed release builds remain planned work. The current audit engine validates supplied structured values; it does not independently read or certify source financial statements.

## License

Original project code is licensed under MIT. Third-party packages and any future integrated repositories retain their own licenses. See [docs/OPEN_SOURCE_LICENSES.md](docs/OPEN_SOURCE_LICENSES.md).
