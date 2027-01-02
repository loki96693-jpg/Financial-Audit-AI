from __future__ import annotations

import csv
import io
from typing import Literal

from fastapi import FastAPI, HTTPException, UploadFile, File
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

app = FastAPI(
    title="Financial Audit AI API",
    version="2.0.0",
    description="Deterministic, traceable financial-statement audit checks.",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173", "http://127.0.0.1:5173"],
    allow_credentials=False,
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)


class AmountPair(BaseModel):
    assets: float = Field(ge=0, allow_inf_nan=False)
    liabilities: float = Field(ge=0, allow_inf_nan=False)
    equity: float = Field(allow_inf_nan=False)


class IncomeStatement(BaseModel):
    revenue: float = Field(allow_inf_nan=False)
    expenses: float = Field(allow_inf_nan=False)
    net_income: float = Field(allow_inf_nan=False)


class CashFlowStatement(BaseModel):
    opening_cash: float = Field(allow_inf_nan=False)
    net_change: float = Field(allow_inf_nan=False)
    closing_cash: float = Field(allow_inf_nan=False)


class EquityStatement(BaseModel):
    opening_equity: float = Field(allow_inf_nan=False)
    movements: float = Field(allow_inf_nan=False)
    closing_equity: float = Field(allow_inf_nan=False)


class LedgerEntry(BaseModel):
    transaction_id: str = Field(min_length=1)
    account: str = Field(min_length=1)
    debit: float = Field(default=0, ge=0, allow_inf_nan=False)
    credit: float = Field(default=0, ge=0, allow_inf_nan=False)
    page: int | None = Field(default=None, ge=1)
    line: int | None = Field(default=None, ge=1)


class AuditRequest(BaseModel):
    entity_name: str = "ไม่ระบุชื่อกิจการ"
    period: str = "ไม่ระบุรอบบัญชี"
    financial_position: AmountPair | None = None
    income_statement: IncomeStatement | None = None
    cash_flow: CashFlowStatement | None = None
    changes_in_equity: EquityStatement | None = None
    documents_received: list[str] = Field(default_factory=list)
    ledger_entries: list[LedgerEntry] = Field(default_factory=list)
    tolerance: float = Field(default=0.01, ge=0, le=1000, allow_inf_nan=False)


class Finding(BaseModel):
    code: str
    severity: Literal["critical", "high", "medium", "low", "info"]
    title: str
    detail: str
    expected: float | str | None = None
    actual: float | str | None = None
    page: int | None = None
    line: int | None = None
    transaction_id: str | None = None


class AuditResponse(BaseModel):
    entity_name: str
    period: str
    status: Literal["passed", "review_required"]
    checks_performed: int
    findings_count: int
    findings: list[Finding]
    disclaimer: str


REQUIRED_DOCUMENTS = {
    "งบแสดงฐานะการเงิน",
    "งบกำไรขาดทุน",
    "งบกระแสเงินสด",
    "งบแสดงการเปลี่ยนแปลงส่วนของเจ้าของ",
    "หมายเหตุประกอบงบการเงิน",
}


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok", "service": "financial-audit-ai-api", "version": "2.0.0"}


@app.post("/api/v1/audits/run", response_model=AuditResponse)
def run_audit(payload: AuditRequest) -> AuditResponse:
    findings: list[Finding] = []
    checks = 0
    missing = sorted(REQUIRED_DOCUMENTS - set(payload.documents_received))
    checks += 1
    for document in missing:
        findings.append(Finding(
            code="DOC_MISSING",
            severity="high",
            title="เอกสารงบการเงินไม่ครบ",
            detail=f"ยังไม่ได้รับเอกสาร: {document}",
            actual="ไม่พบเอกสาร",
        ))

    if payload.financial_position is not None:
        checks += 1
        fp = payload.financial_position
        expected = fp.liabilities + fp.equity
        if abs(fp.assets - expected) > payload.tolerance:
            findings.append(Finding(
                code="BS_NOT_BALANCED",
                severity="critical",
                title="งบแสดงฐานะการเงินไม่สมดุล",
                detail="สินทรัพย์รวมต้องเท่ากับหนี้สินรวมบวกส่วนของเจ้าของ",
                expected=round(expected, 2),
                actual=round(fp.assets, 2),
            ))

    if payload.income_statement is not None:
        checks += 1
        inc = payload.income_statement
        expected = inc.revenue - inc.expenses
        if abs(inc.net_income - expected) > payload.tolerance:
            findings.append(Finding(
                code="INCOME_MISMATCH",
                severity="high",
                title="กำไรสุทธิไม่ตรงกับรายได้หักค่าใช้จ่าย",
                detail="ตรวจสอบการจัดประเภทรายได้ ค่าใช้จ่าย และรายการปรับปรุง",
                expected=round(expected, 2),
                actual=round(inc.net_income, 2),
            ))

    if payload.cash_flow is not None:
        checks += 1
        cf = payload.cash_flow
        expected = cf.opening_cash + cf.net_change
        if abs(cf.closing_cash - expected) > payload.tolerance:
            findings.append(Finding(
                code="CASH_FLOW_MISMATCH",
                severity="high",
                title="เงินสดปลายงวดไม่สัมพันธ์กับกระแสเงินสดสุทธิ",
                detail="เงินสดปลายงวดควรเท่ากับเงินสดต้นงวดบวกกระแสเงินสดสุทธิ",
                expected=round(expected, 2),
                actual=round(cf.closing_cash, 2),
            ))

    if payload.changes_in_equity is not None:
        checks += 1
        eq = payload.changes_in_equity
        expected = eq.opening_equity + eq.movements
        if abs(eq.closing_equity - expected) > payload.tolerance:
            findings.append(Finding(
                code="EQUITY_ROLL_FORWARD_MISMATCH",
                severity="high",
                title="ยอดส่วนของเจ้าของปลายงวดไม่สัมพันธ์กับรายการเคลื่อนไหว",
                detail="ตรวจสอบยอดต้นงวด กำไรขาดทุน เงินปันผล และรายการเปลี่ยนแปลงอื่น",
                expected=round(expected, 2),
                actual=round(eq.closing_equity, 2),
            ))

    if payload.ledger_entries:
        checks += 1
        debit_total = sum(item.debit for item in payload.ledger_entries)
        credit_total = sum(item.credit for item in payload.ledger_entries)
        if abs(debit_total - credit_total) > payload.tolerance:
            findings.append(Finding(
                code="LEDGER_OUT_OF_BALANCE",
                severity="critical",
                title="ยอดเดบิตและเครดิตไม่เท่ากัน",
                detail="ยอดรวมเดบิตของรายการที่ส่งมาต้องเท่ากับยอดรวมเครดิต",
                expected=round(debit_total, 2),
                actual=round(credit_total, 2),
            ))
        seen: set[str] = set()
        for entry in payload.ledger_entries:
            if entry.transaction_id in seen:
                findings.append(Finding(
                    code="DUPLICATE_TRANSACTION",
                    severity="medium",
                    title="พบเลขที่รายการซ้ำ",
                    detail=f"พบ transaction_id ซ้ำ: {entry.transaction_id}",
                    page=entry.page,
                    line=entry.line,
                    transaction_id=entry.transaction_id,
                ))
            seen.add(entry.transaction_id)

    return AuditResponse(
        entity_name=payload.entity_name,
        period=payload.period,
        status="review_required" if findings else "passed",
        checks_performed=checks,
        findings_count=len(findings),
        findings=findings,
        disclaimer="ผลนี้เป็นการตรวจสอบตามกฎที่กำหนด ไม่ใช่ความเห็นผู้สอบบัญชีและต้องตรวจสอบหลักฐานต้นฉบับ",
    )


@app.post("/api/v1/import/csv")
async def inspect_csv(file: UploadFile = File(...)) -> dict[str, object]:
    if not file.filename or not file.filename.lower().endswith(".csv"):
        raise HTTPException(status_code=400, detail="รองรับเฉพาะไฟล์ CSV ในรุ่นนี้")
    raw = await file.read()
    if len(raw) > 10 * 1024 * 1024:
        raise HTTPException(status_code=413, detail="ไฟล์มีขนาดเกิน 10 MB")
    try:
        text = raw.decode("utf-8-sig")
        reader = csv.DictReader(io.StringIO(text))
        rows = list(reader)
    except (UnicodeDecodeError, csv.Error) as exc:
        raise HTTPException(status_code=400, detail="อ่านไฟล์ CSV ไม่สำเร็จ กรุณาตรวจ encoding และรูปแบบไฟล์") from exc
    return {"filename": file.filename, "columns": reader.fieldnames or [], "row_count": len(rows), "preview": rows[:20]}
