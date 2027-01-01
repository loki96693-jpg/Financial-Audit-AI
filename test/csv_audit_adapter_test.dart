import 'package:flutter_test/flutter_test.dart';
import 'package:financial_audit_ai/csv_audit_adapter.dart';
import 'package:financial_audit_ai/csv_statement_parser.dart';

void main() {
  final parser = CsvFinancialStatementParser();

  test('runs four reconciliations for a complete CSV row', () {
    final parsed = parser.parse(
      'สินทรัพย์รวม,หนี้สินรวม,ส่วนของเจ้าของ,รายได้รวม,ค่าใช้จ่ายรวม,กำไรสุทธิ,เงินสดต้นงวด,กระแสเงินสดสุทธิ,เงินสดปลายงวด,ส่วนของเจ้าของต้นงวด,รายการเคลื่อนไหวสุทธิ,ส่วนของเจ้าของปลายงวด\n'
      '150,50,100,200,100,100,20,5,25,80,20,100',
    );
    final result = auditCsvStatementRow(parsed.rows.single);
    expect(result.checksPerformed, 4);
    expect(result.findings, isEmpty);
  });

  test('reports accounting mismatches from CSV values', () {
    final parsed = parser.parse(
      'assets,liabilities,equity,revenue,expenses,net income,opening cash,net cash movement,closing cash,opening equity,equity movements,closing equity\n'
      '151,50,100,200,100,99,20,5,26,80,20,101',
    );
    final result = auditCsvStatementRow(parsed.rows.single);
    expect(result.findings.map((item) => item.code), containsAll([
      'BS_NOT_BALANCED', 'INCOME_MISMATCH', 'CASH_FLOW_MISMATCH',
      'EQUITY_ROLL_FORWARD_MISMATCH',
    ]));
  });

  test('rejects incomplete CSV rows rather than treating missing amounts as zero', () {
    final parsed = parser.parse('assets,revenue\n150,200');
    expect(
      () => auditCsvStatementRow(parsed.rows.single),
      throwsA(isA<CsvStatementParseException>()
          .having((error) => error.message, 'message', contains('ขาดข้อมูลที่จำเป็น'))),
    );
  });
}
