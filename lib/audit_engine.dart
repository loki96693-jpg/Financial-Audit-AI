class AuditFinding {
  const AuditFinding({
    required this.code,
    required this.title,
    required this.detail,
    required this.expected,
    required this.actual,
  });

  final String code;
  final String title;
  final String detail;
  final double? expected;
  final double? actual;
}

class AuditResult {
  const AuditResult({required this.checksPerformed, required this.findings});

  final int checksPerformed;
  final List<AuditFinding> findings;

  bool get passed => findings.isEmpty;
}

class FinancialAuditInput {
  const FinancialAuditInput({
    required this.assets,
    required this.liabilities,
    required this.equity,
    required this.revenue,
    required this.expenses,
    required this.netIncome,
    required this.openingCash,
    required this.netCashMovement,
    required this.closingCash,
    required this.openingEquity,
    required this.equityMovements,
    required this.closingEquity,
    required this.documentsReceived,
    this.tolerance = 0.01,
  });

  final double assets;
  final double liabilities;
  final double equity;
  final double revenue;
  final double expenses;
  final double netIncome;
  final double openingCash;
  final double netCashMovement;
  final double closingCash;
  final double openingEquity;
  final double equityMovements;
  final double closingEquity;
  final Set<String> documentsReceived;
  final double tolerance;
}

const requiredFinancialDocuments = <String>[
  'งบแสดงฐานะการเงิน',
  'งบกำไรขาดทุน',
  'งบกระแสเงินสด',
  'งบแสดงการเปลี่ยนแปลงส่วนของเจ้าของ',
  'หมายเหตุประกอบงบการเงิน',
];

AuditResult runFinancialAudit(FinancialAuditInput input) {
  if (!input.tolerance.isFinite || input.tolerance < 0) {
    throw ArgumentError.value(input.tolerance, 'tolerance', 'ต้องเป็นค่าจำกัดและไม่ติดลบ');
  }

  final amounts = <String, double>{
    'assets': input.assets,
    'liabilities': input.liabilities,
    'equity': input.equity,
    'revenue': input.revenue,
    'expenses': input.expenses,
    'netIncome': input.netIncome,
    'openingCash': input.openingCash,
    'netCashMovement': input.netCashMovement,
    'closingCash': input.closingCash,
    'openingEquity': input.openingEquity,
    'equityMovements': input.equityMovements,
    'closingEquity': input.closingEquity,
  };
  for (final entry in amounts.entries) {
    if (!entry.value.isFinite) {
      throw ArgumentError.value(entry.value, entry.key, 'ยอดเงินต้องเป็นตัวเลขจำกัด');
    }
  }

  final findings = <AuditFinding>[];

  void compare(String code, String title, String detail, double expected, double actual) {
    // Finite source values can still overflow when combined (for example,
    // liabilities + equity). Never report an infinite derived amount as an
    // audit expectation; fail explicitly so the caller can correct the input.
    if (!expected.isFinite || !actual.isFinite) {
      throw ArgumentError('ยอดเงินที่คำนวณได้เกินขอบเขตตัวเลขที่รองรับ: $code');
    }
    if ((expected - actual).abs() > input.tolerance) {
      findings.add(AuditFinding(
        code: code,
        title: title,
        detail: detail,
        expected: expected,
        actual: actual,
      ));
    }
  }

  for (final document in requiredFinancialDocuments) {
    if (!input.documentsReceived.contains(document)) {
      findings.add(AuditFinding(
        code: 'DOC_MISSING',
        title: 'เอกสารงบการเงินไม่ครบ',
        detail: 'ยังไม่ได้รับเอกสาร: $document',
        expected: null,
        actual: null,
      ));
    }
  }

  compare(
    'BS_NOT_BALANCED',
    'งบแสดงฐานะการเงินไม่สมดุล',
    'สินทรัพย์รวมต้องเท่ากับหนี้สินรวมบวกส่วนของเจ้าของ',
    input.liabilities + input.equity,
    input.assets,
  );
  compare(
    'INCOME_MISMATCH',
    'กำไรสุทธิไม่ตรงกับรายได้หักค่าใช้จ่าย',
    'ตรวจสอบการจัดประเภทรายได้ ค่าใช้จ่าย และรายการปรับปรุง',
    input.revenue - input.expenses,
    input.netIncome,
  );
  compare(
    'CASH_FLOW_MISMATCH',
    'เงินสดปลายงวดไม่สัมพันธ์กับกระแสเงินสดสุทธิ',
    'เงินสดปลายงวดควรเท่ากับเงินสดต้นงวดบวกกระแสเงินสดสุทธิ',
    input.openingCash + input.netCashMovement,
    input.closingCash,
  );
  compare(
    'EQUITY_ROLL_FORWARD_MISMATCH',
    'ส่วนของเจ้าของปลายงวดไม่สัมพันธ์กับรายการเคลื่อนไหว',
    'ตรวจสอบยอดต้นงวด กำไรขาดทุน เงินปันผล และรายการเปลี่ยนแปลงอื่น',
    input.openingEquity + input.equityMovements,
    input.closingEquity,
  );

  return AuditResult(checksPerformed: 9, findings: findings);
}
