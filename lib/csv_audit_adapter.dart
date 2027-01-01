import 'audit_engine.dart';
import 'csv_statement_parser.dart';

const csvAuditRequiredFields = <String>[
  'assets', 'liabilities', 'equity', 'revenue', 'expenses', 'netIncome',
  'openingCash', 'netCashMovement', 'closingCash', 'openingEquity',
  'equityMovements', 'closingEquity',
];

/// Runs four numeric reconciliations for one complete CSV row.
/// Document completeness is excluded because a CSV row cannot prove receipt
/// of the five source documents.
AuditResult auditCsvStatementRow(CsvStatementRow row, {double tolerance = 0.01}) {
  final missing = csvAuditRequiredFields.where((field) => !row.values.containsKey(field)).toList();
  if (missing.isNotEmpty) {
    throw CsvStatementParseException(
      'แถว ${row.sourceRow} ขาดข้อมูลที่จำเป็น: ${missing.join(', ')}',
    );
  }

  final values = row.values;
  final result = runFinancialAudit(FinancialAuditInput(
    assets: values['assets']!,
    liabilities: values['liabilities']!,
    equity: values['equity']!,
    revenue: values['revenue']!,
    expenses: values['expenses']!,
    netIncome: values['netIncome']!,
    openingCash: values['openingCash']!,
    netCashMovement: values['netCashMovement']!,
    closingCash: values['closingCash']!,
    openingEquity: values['openingEquity']!,
    equityMovements: values['equityMovements']!,
    closingEquity: values['closingEquity']!,
    documentsReceived: requiredFinancialDocuments.toSet(),
    tolerance: tolerance,
  ));
  return AuditResult(
    checksPerformed: 4,
    findings: result.findings.where((finding) => finding.code != 'DOC_MISSING').toList(),
  );
}
