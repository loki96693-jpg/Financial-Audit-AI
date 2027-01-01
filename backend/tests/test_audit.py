from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "ok"


def test_balanced_statements_pass():
    response = client.post("/api/v1/audits/run", json={
        "documents_received": [
            "งบแสดงฐานะการเงิน", "งบกำไรขาดทุน", "งบกระแสเงินสด",
            "งบแสดงการเปลี่ยนแปลงส่วนของเจ้าของ", "หมายเหตุประกอบงบการเงิน"
        ],
        "financial_position": {"assets": 150, "liabilities": 50, "equity": 100},
        "income_statement": {"revenue": 200, "expenses": 100, "net_income": 100},
        "cash_flow": {"opening_cash": 20, "net_change": 5, "closing_cash": 25},
        "changes_in_equity": {"opening_equity": 80, "movements": 20, "closing_equity": 100},
        "ledger_entries": [
            {"transaction_id": "JV-001", "account": "Cash", "debit": 100, "credit": 0},
            {"transaction_id": "JV-002", "account": "Revenue", "debit": 0, "credit": 100}
        ]
    })
    assert response.status_code == 200
    assert response.json()["status"] == "passed"
    assert response.json()["findings_count"] == 0


def test_detects_unbalanced_balance_sheet():
    response = client.post("/api/v1/audits/run", json={
        "documents_received": [],
        "financial_position": {"assets": 100, "liabilities": 30, "equity": 50}
    })
    data = response.json()
    assert data["status"] == "review_required"
    assert "BS_NOT_BALANCED" in [finding["code"] for finding in data["findings"]]
    assert "DOC_MISSING" in [finding["code"] for finding in data["findings"]]


def test_detects_duplicate_ledger_reference():
    response = client.post("/api/v1/audits/run", json={
        "ledger_entries": [
            {"transaction_id": "DUP-1", "account": "Cash", "debit": 10, "credit": 0, "page": 2, "line": 8},
            {"transaction_id": "DUP-1", "account": "Sales", "debit": 0, "credit": 10, "page": 3, "line": 4}
        ]
    })
    codes = [finding["code"] for finding in response.json()["findings"]]
    assert "DUPLICATE_TRANSACTION" in codes


def test_rejects_non_csv_upload():
    response = client.post("/api/v1/import/csv", files={"file": ("test.pdf", b"not csv", "application/pdf")})
    assert response.status_code == 400
