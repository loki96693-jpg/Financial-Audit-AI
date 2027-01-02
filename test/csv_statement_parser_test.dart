import 'package:flutter_test/flutter_test.dart';
import 'package:financial_audit_ai/csv_statement_parser.dart';

void main() {
  final parser = CsvFinancialStatementParser();

  test('parses Thai and English financial headers and comma-formatted amounts', () {
    final result = parser.parse(
      'สินทรัพย์รวม,หนี้สินรวม,ส่วนของเจ้าของ,Net Income\n'
      '"1,500,000",600000,900000,250000',
    );
    expect(result.rows, hasLength(1));
    expect(result.rows.single.values['assets'], 1500000);
    expect(result.rows.single.values['liabilities'], 600000);
    expect(result.rows.single.values['equity'], 900000);
    expect(result.rows.single.values['netIncome'], 250000);
  });

  test('ignores period metadata without reporting it as an unknown amount column', () {
    final result = parser.parse('period,Revenue,Expenses\\nFY2026,1000,700');
    expect(result.rows, hasLength(1));
    expect(result.rows.single.values, {'revenue': 1000, 'expenses': 700});
    expect(result.unmappedHeaders, isEmpty);
  });

  test('supports quoted commas, escaped quotes and negative amounts', () {
    final result = parser.parse(
      'Description,Expenses\n'
      '"Audit, ""adjustment""","(12,500)"',
    );
    expect(result.rows.single.values['expenses'], -12500);
    expect(result.unmappedHeaders, contains('Description'));
  });

  test('ignores empty lines and empty numeric cells', () {
    final result = parser.parse('Revenue,Expenses\n1000,\n\n');
    expect(result.rows, hasLength(1));
    expect(result.rows.single.values, {'revenue': 1000});
  });

  test('reports invalid numeric cells with source row and header', () {
    expect(
      () => parser.parse('สินทรัพย์รวม\nabc'),
      throwsA(isA<CsvStatementParseException>()
          .having((error) => error.message, 'message', contains('แถว 2'))),
    );
  });

  test('rejects malformed quotes and unsupported headers', () {
    expect(() => parser.parse('สินทรัพย์รวม\n"100'),
        throwsA(isA<CsvStatementParseException>()));
    expect(() => parser.parse('ชื่อบัญชี,ยอด\nเงินสด,100'),
        throwsA(isA<CsvStatementParseException>()));
  });

  test('rejects rows with a different number of columns', () {
    expect(
      () => parser.parse('Revenue,Expenses\n100,200,300'),
      throwsA(isA<CsvStatementParseException>()),
    );
  });

  test('parses currency codes and symbols with accounting negatives', () {
    final result = parser.parse(
      'Revenue,Expenses,Net Income,Assets\n'
      '"THB 1,500","USD (250)","\$(100)","฿2,000"',
    );
    expect(result.rows.single.values['revenue'], 1500);
    expect(result.rows.single.values['expenses'], -250);
    expect(result.rows.single.values['netIncome'], -100);
    expect(result.rows.single.values['assets'], 2000);
  });

  test('rejects non-finite and malformed currency values', () {
    expect(() => parser.parse('Revenue\nNaN'),
        throwsA(isA<CsvStatementParseException>()));
    expect(() => parser.parse('Revenue\nTHB 12abc'),
        throwsA(isA<CsvStatementParseException>()));
  });

}
