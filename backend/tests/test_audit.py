from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)

REQUIRED_DOCS = [
    "งบแสดงฐานะการเงิน",
    "งบกำไรขาดทุน",
    "งบกระแสเงินสด",
    "งบแสดงการเปลี่ยนแปลงส่วนของเจ้าของ",
    "หมายเหตุประกอบงบการเงิน",
]


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {
        "status": "ok",
        "service": "financial-audit-ai-api",
        "version": "2.0.0",
    }


def test_balanced_statements_pass():
    response = client.post("/api/v1/audits/run", json={
        "documents_received": REQUIRED_DOCS,
        "financial_position": {"assets": 150, "liabilities": 50, "equity": 100},
        "income_statement": {"revenue": 200, "expenses": 100, "net_income": 100},
        "cash_flow": {"opening_cash": 20, "net_change": 5, "closing_cash": 25},
        "changes_in_equity": {"opening_equity": 80, "movements": 20, "closing_equity": 100},
        "ledger_entries": [
            {"transaction_id": "JV-001", "account": "Cash", "debit": 100, "credit": 0},
            {"transaction_id": "JV-002", "account": "Revenue", "debit": 0, "credit": 100},
        ],
    })
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "passed"
    assert data["findings_count"] == 0
    assert data["checks_performed"] == 6


def test_detects_unbalanced_balance_sheet_and_missing_documents():
    response = client.post("/api/v1/audits/run", json={
        "documents_received": [],
        "financial_position": {"assets": 100, "liabilities": 30, "equity": 50},
    })
    data = response.json()
    codes = [finding["code"] for finding in data["findings"]]
    assert response.status_code == 200
    assert data["status"] == "review_required"
    assert "BS_NOT_BALANCED" in codes
    assert codes.count("DOC_MISSING") == len(REQUIRED_DOCS)


def test_detects_income_cashflow_and_equity_mismatches():
    response = client.post("/api/v1/audits/run", json={
        "income_statement": {"revenue": 100, "expenses": 30, "net_income": 60},
        "cash_flow": {"opening_cash": 10, "net_change": 5, "closing_cash": 20},
        "changes_in_equity": {"opening_equity": 50, "movements": 10, "closing_equity": 70},
    })
    codes = {finding["code"] for finding in response.json()["findings"]}
    assert {"INCOME_MISMATCH", "CASH_FLOW_MISMATCH", "EQUITY_ROLL_FORWARD_MISMATCH"} <= codes


def test_detects_unbalanced_ledger_and_duplicate_reference_with_location():
    response = client.post("/api/v1/audits/run", json={
        "ledger_entries": [
            {"transaction_id": "DUP-1", "account": "Cash", "debit": 10, "credit": 0, "page": 2, "line": 8},
            {"transaction_id": "DUP-1", "account": "Sales", "debit": 0, "credit": 7, "page": 3, "line": 4},
        ],
    })
    findings = response.json()["findings"]
    by_code = {finding["code"]: finding for finding in findings}
    assert "LEDGER_OUT_OF_BALANCE" in by_code
    assert "DUPLICATE_TRANSACTION" in by_code
    assert by_code["DUPLICATE_TRANSACTION"]["page"] == 3
    assert by_code["DUPLICATE_TRANSACTION"]["line"] == 4


def test_tolerance_boundary_is_accepted():
    response = client.post("/api/v1/audits/run", json={
        "tolerance": 0.01,
        "financial_position": {"assets": 100.005, "liabilities": 50, "equity": 50},
    })
    assert "BS_NOT_BALANCED" not in [f["code"] for f in response.json()["findings"]]


def test_rejects_negative_ledger_amount():
    response = client.post("/api/v1/audits/run", json={
        "ledger_entries": [
            {"transaction_id": "NEG-1", "account": "Cash", "debit": -1, "credit": 0},
        ],
    })
    assert response.status_code == 422


def test_rejects_non_finite_amounts():
    response = client.post("/api/v1/audits/run", json={
        "financial_position": {"assets": "NaN", "liabilities": 10, "equity": 10},
    })
    assert response.status_code == 422


def test_rejects_non_csv_upload():
    response = client.post(
        "/api/v1/import/csv",
        files={"file": ("test.pdf", b"not csv", "application/pdf")},
    )
    assert response.status_code == 400


def test_imports_utf8_bom_csv_and_limits_preview_to_twenty_rows():
    rows = "id,amount\\n" + "".join(f"{i},{i * 10}\\n" for i in range(1, 22))
    response = client.post(
        "/api/v1/import/csv",
        files={"file": ("ledger.csv", ("\\ufeff" + rows).encode("utf-8"), "text/csv")},
    )
    data = response.json()
    assert response.status_code == 200
    assert data["columns"] == ["id", "amount"]
    assert data["row_count"] == 21
    assert len(data["preview"]) == 20


def test_rejects_csv_larger_than_ten_megabytes():
    response = client.post(
        "/api/v1/import/csv",
        files={"file": ("large.csv", b"x" * (10 * 1024 * 1024 + 1), "text/csv")},
    )
    assert response.status_code == 413
