# Financial Audit AI API

FastAPI service for deterministic financial-statement validation.

## Run locally

```bash
python -m venv .venv
source .venv/bin/activate  # Windows: .venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

Open `/docs` for the interactive API documentation.

## Endpoints

- `GET /health`
- `POST /api/v1/audits/run` — validates supplied statement totals, statement completeness, ledger debit/credit equality, and duplicate transaction IDs.
- `POST /api/v1/import/csv` — safely previews CSV files up to 10 MB.

This is an initial rules engine. PDF/XLSX/image OCR, database persistence, authentication, and AI-assisted explanations are not implemented yet.
