# Financial Audit AI 2.0 — Architecture

## Product targets

- Android: Flutter application in `lib/`
- Windows: Flutter desktop target (build workflow to be added after Windows runner validation)
- Web: React + Vite application in `web-react/`
- API: FastAPI service in `backend/`
- CI: GitHub Actions

## Audit domains

1. Statement of financial position
2. Income statement
3. Cash flow statement
4. Statement of changes in equity
5. Notes to financial statements
6. General ledger and journal entries
7. Cross-statement reconciliation and audit trail

## First implemented API rules

- Required-statement completeness
- Assets = liabilities + equity
- Revenue - expenses = net income
- Opening cash + net cash movement = closing cash
- Opening equity + movements = closing equity
- Total ledger debits = total ledger credits
- Duplicate transaction reference detection
- CSV preview with file-size limit

Every finding has a stable rule code, severity, description and optional page/line/transaction reference. The engine must not fabricate a page or line when the source has not supplied one.

## Planned ingestion and evidence model

- PDF text extraction with page coordinates
- XLSX/CSV tabular extraction
- Image OCR with confidence and human correction
- Source file hash, page number, sheet name, row/column and extracted text
- Mapping approval before financial calculations

## Security requirements before production

- Authentication and role-based access control
- Tenant isolation and encrypted transport/storage
- Secrets only in environment/Actions secrets
- File type, size, malware and archive-bomb controls
- Audit log for uploads, rule changes and report exports
- Backups, retention policy and deletion workflow

## Important limitation

This repository is an initial working foundation, not a production audit opinion system. Rules and mappings must be validated against Thai accounting standards, applicable reporting frameworks and real test datasets before operational use.
