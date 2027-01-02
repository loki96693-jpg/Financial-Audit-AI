import 'package:flutter_test/flutter_test.dart';
import 'package:financial_audit_ai/audit_engine.dart';

FinancialAuditInput sample({
  double assets = 150,
  double liabilities = 50,
  double equity = 100,
  double revenue = 200,
  double expenses = 100,
  double netIncome = 100,
  double openingCash = 20,
  double netCashMovement = 5,
  double closingCash = 25,
  double openingEquity = 80,
  double equityMovements = 20,
  double closingEquity = 100,
  Set<String>? documents,
  double tolerance = 0.01,
}) => FinancialAuditInput(
  assets: assets,
  liabilities: liabilities,
  equity: equity,
  revenue: revenue,
  expenses: expenses,
  netIncome: netIncome,
  openingCash: openingCash,
  netCashMovement: netCashMovement,
  closingCash: closingCash,
  openingEquity: openingEquity,
  equityMovements: equityMovements,
  closingEquity: closingEquity,
  documentsReceived: documents ?? requiredFinancialDocuments.toSet(),
  tolerance: tolerance,
);

void main() {
  test('balanced statements and complete documents pass', () {
    final result = runFinancialAudit(sample());
    expect(result.passed, isTrue);
    expect(result.checksPerformed, 9);
    expect(result.findings, isEmpty);
  });

  test('detects all four statement reconciliation errors', () {
    final result = runFinancialAudit(sample(
      assets: 151,
      netIncome: 99,
      closingCash: 26,
      closingEquity: 101,
    ));
    expect(
      result.findings.map((finding) => finding.code).toSet(),
      containsAll({
        'BS_NOT_BALANCED',
        'INCOME_MISMATCH',
        'CASH_FLOW_MISMATCH',
        'EQUITY_ROLL_FORWARD_MISMATCH',
      }),
    );
  });

  test('reports each missing required document', () {
    final result = runFinancialAudit(sample(documents: {'งบกำไรขาดทุน'}));
    final missing = result.findings.where((finding) => finding.code == 'DOC_MISSING');
    expect(missing.length, requiredFinancialDocuments.length - 1);
  });

  test('accepts differences within tolerance', () {
    final result = runFinancialAudit(sample(assets: 150.005));
    expect(result.findings.where((finding) => finding.code == 'BS_NOT_BALANCED'), isEmpty);
  });

  test('rejects negative or non-finite tolerance', () {
    expect(
      () => runFinancialAudit(sample(tolerance: -0.01)),
      throwsArgumentError,
    );
    expect(
      () => runFinancialAudit(sample(tolerance: double.nan)),
      throwsArgumentError,
    );
  });

  test('rejects non-finite financial amounts', () {
    expect(
      () => runFinancialAudit(sample(assets: double.infinity)),
      throwsArgumentError,
    );
  });

  test('rejects overflow in derived financial calculations', () {
    expect(
      () => runFinancialAudit(sample(
        liabilities: double.maxFinite,
        equity: double.maxFinite,
      )),
      throwsArgumentError,
    );
  });

  test('reports expected and actual values for exceptions', () {
    final finding = runFinancialAudit(sample(assets: 140)).findings.single;
    expect(finding.code, 'BS_NOT_BALANCED');
    expect(finding.expected, 150);
    expect(finding.actual, 140);
  });
}
