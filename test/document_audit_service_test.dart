import 'dart:io';
import 'dart:convert';

import 'package:archive/archive.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:financial_audit_ai/document_audit_service.dart';

void main() {

  test('extracts financial values from a labeled TXT file', () async {
    final file = File('${Directory.systemTemp.path}/audit_service_test.txt');
    await file.writeAsString('''
assets: 150
liabilities: 50
equity: 100
revenue: 200
expenses: 100
netIncome: 100
openingCash: 20
netCashMovement: 5
closingCash: 25
openingEquity: 80
equityMovements: 20
closingEquity: 100
''');
    addTearDown(() async { if (await file.exists()) await file.delete(); });
    final report = await DocumentAuditService().auditFile(file.path, 'sample.txt');
    expect(report.format, 'TXT');
    expect(report.checkedRows, 1);
    expect(report.findings, isEmpty);
  });

  test('extracts financial values from JSON key-value data', () async {
    final file = File('${Directory.systemTemp.path}/audit_service_test.json');
    await file.writeAsString('''
{"assets":150,"liabilities":50,"equity":100,"revenue":200,
"expenses":100,"netIncome":100,"openingCash":20,"netCashMovement":5,
"closingCash":25,"openingEquity":80,"equityMovements":20,"closingEquity":100}
''');
    addTearDown(() async { if (await file.exists()) await file.delete(); });
    final report = await DocumentAuditService().auditFile(file.path, 'sample.json');
    expect(report.format, 'JSON');
    expect(report.checkedRows, 1);
    expect(report.findings, isEmpty);
  });


  test('audits an imported CSV and reports row-level findings', () async {
    final file = File('${Directory.systemTemp.path}/audit_service_test.csv');
    await file.writeAsString(
      'assets,liabilities,equity,revenue,expenses,net income,opening cash,net cash movement,closing cash,opening equity,equity movements,closing equity\n'
      '151,50,100,200,100,99,20,5,26,80,20,101\n'
      '150,50,100,200,100,100,20,5,25,80,20,100',
    );
    addTearDown(() async { if (await file.exists()) await file.delete(); });
    final report = await DocumentAuditService().auditFile(file.path, 'sample.csv');
    expect(report.checkedRows, 2);
    expect(report.findings, isNotEmpty);
    expect(report.findings.any((item) => item.contains('แถว 2')), isTrue);
  });

  test('does not classify incomplete CSV rows as passed', () async {
    final file = File('${Directory.systemTemp.path}/audit_service_incomplete.csv');
    await file.writeAsString('assets,revenue\n100,200');
    addTearDown(() async { if (await file.exists()) await file.delete(); });
    final report = await DocumentAuditService().auditFile(file.path, 'incomplete.csv');
    expect(report.checkedRows, 0);
    expect(report.messages, isNotEmpty);
  });

  test('extracts financial values from XML elements', () async {
    const xml = '''<statement>
      <assets>150</assets><liabilities>50</liabilities><equity>100</equity>
      <revenue>200</revenue><expenses>100</expenses><netIncome>100</netIncome>
      <openingCash>20</openingCash><netCashMovement>5</netCashMovement><closingCash>25</closingCash>
      <openingEquity>80</openingEquity><equityMovements>20</equityMovements><closingEquity>100</closingEquity>
    </statement>''';
    final file = File('${Directory.systemTemp.path}/audit_service_test.xml');
    await file.writeAsString(xml);
    addTearDown(() async { if (await file.exists()) await file.delete(); });
    final report = await DocumentAuditService().auditFile(file.path, 'sample.xml');
    expect(report.format, 'XML');
    expect(report.checkedRows, 1);
    expect(report.findings, isEmpty);
  });

  test('extracts financial values from a DOCX document body', () async {
    const labels = [
      'assets: 150', 'liabilities: 50', 'equity: 100', 'revenue: 200',
      'expenses: 100', 'netIncome: 100', 'openingCash: 20',
      'netCashMovement: 5', 'closingCash: 25', 'openingEquity: 80',
      'equityMovements: 20', 'closingEquity: 100',
    ];
    final paragraphs = labels.map((line) => '<w:p><w:r><w:t>$line</w:t></w:r></w:p>').join();
    final documentXml = utf8.encode(
      '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>$paragraphs</w:body></w:document>',
    );
    final archive = Archive()
      ..addFile(ArchiveFile('word/document.xml', documentXml.length, documentXml));
    final bytes = ZipEncoder().encode(archive)!;
    final file = File('${Directory.systemTemp.path}/audit_service_test.docx');
    await file.writeAsBytes(bytes);
    addTearDown(() async { if (await file.exists()) await file.delete(); });
    final report = await DocumentAuditService().auditFile(file.path, 'sample.docx');
    expect(report.format, 'DOCX');
    expect(report.checkedRows, 1);
    expect(report.findings, isEmpty);
  });

  test('rejects malformed JSON without reporting a successful audit', () async {
    final file = File('${Directory.systemTemp.path}/audit_service_invalid.json');
    await file.writeAsString('{"assets": 100,');
    addTearDown(() async { if (await file.exists()) await file.delete(); });
    final report = await DocumentAuditService().auditFile(file.path, 'invalid.json');
    expect(report.checkedRows, 0);
    expect(report.findings, isEmpty);
    expect(report.messages.any((message) => message.contains('JSON')), isTrue);
  });

  test('does not mark incomplete TXT data as audited', () async {
    final file = File('${Directory.systemTemp.path}/audit_service_incomplete.txt');
    await file.writeAsString('assets: 100\nrevenue: 200\n');
    addTearDown(() async { if (await file.exists()) await file.delete(); });
    final report = await DocumentAuditService().auditFile(file.path, 'incomplete.txt');
    expect(report.checkedRows, 0);
    expect(report.messages, isNotEmpty);
  });


  test('parses currency-prefixed and parenthesized negative amounts', () async {
    final file = File('${Directory.systemTemp.path}/audit_service_currency.txt');
    await file.writeAsString('''
assets: 150.00 ฿
liabilities: 50 THB
equity: USD 100
revenue: 200
expenses: 100
netIncome: 100
openingCash: 20
netCashMovement: (5)
closingCash: 15
openingEquity: 80
equityMovements: 20
closingEquity: 100
''');
    addTearDown(() async { if (await file.exists()) await file.delete(); });
    final report = await DocumentAuditService().auditFile(file.path, 'currency.txt');
    expect(report.checkedRows, 1);
    expect(report.findings, isEmpty);
  });

  test('clearly rejects legacy XLS instead of treating it as XLSX', () async {
    final file = File('${Directory.systemTemp.path}/legacy.xls');
    await file.writeAsBytes([0, 1, 2, 3]);
    addTearDown(() async { if (await file.exists()) await file.delete(); });
    final report = await DocumentAuditService().auditFile(file.path, 'legacy.xls');
    expect(report.checkedRows, 0);
    expect(report.messages.single, contains('.xls'));
    expect(report.messages.single, contains('.xlsx'));
  });


  test('rejects malformed labeled amounts instead of truncating them', () async {
    final file = File('${Directory.systemTemp.path}/audit_service_malformed_amount.txt');
    await file.writeAsString('''
assets: 150
liabilities: 50
equity: 100
revenue: 100abc
expenses: 100
netIncome: 100
openingCash: 20
netCashMovement: 5
closingCash: 25
openingEquity: 80
equityMovements: 20
closingEquity: 100
''');
    addTearDown(() async { if (await file.exists()) await file.delete(); });
    final report = await DocumentAuditService().auditFile(file.path, 'malformed.txt');
    expect(report.checkedRows, 0);
    expect(report.findings, isEmpty);
    expect(report.messages.any((message) => message.contains('ไม่พบจำนวนเงิน')), isTrue);
  });


  test('rejects malformed separators and unbalanced accounting negatives', () async {
    const invalidAmounts = ['1,00', '12,34,567', '(250', '250)', '100.00xyz'];
    for (var index = 0; index < invalidAmounts.length; index++) {
      final file = File('${Directory.systemTemp.path}/audit_bad_amount_$index.txt');
      await file.writeAsString('''
assets: 150
liabilities: 50
equity: 100
revenue: ${invalidAmounts[index]}
expenses: 100
netIncome: 100
openingCash: 20
netCashMovement: 5
closingCash: 25
openingEquity: 80
equityMovements: 20
closingEquity: 100
''');
      final report = await DocumentAuditService().auditFile(file.path, 'bad_amount.txt');
      expect(report.checkedRows, 0, reason: 'must reject ${invalidAmounts[index]}');
      expect(report.findings, isEmpty);
      expect(report.messages.any((message) => message.contains('ไม่พบจำนวนเงิน')), isTrue);
      if (await file.exists()) await file.delete();
    }
  });

  test('returns a failure report for a corrupt PDF instead of crashing', () async {
    final file = File('${Directory.systemTemp.path}/audit_service_corrupt.pdf');
    await file.writeAsBytes([0, 1, 2, 3, 4, 5]);
    addTearDown(() async { if (await file.exists()) await file.delete(); });
    final report = await DocumentAuditService().auditFile(file.path, 'corrupt.pdf');
    expect(report.checkedRows, 0);
    expect(report.findings, isEmpty);
    expect(report.messages, isNotEmpty);
  });

  test('returns a failure report when the selected file no longer exists', () async {
    final path = '${Directory.systemTemp.path}/audit_missing_${DateTime.now().microsecondsSinceEpoch}.csv';
    final report = await DocumentAuditService().auditFile(path, 'missing.csv');
    expect(report.checkedRows, 0);
    expect(report.findings, isEmpty);
    expect(report.messages, isNotEmpty);
  });


  test('imports a realistic financial statement fixture and detects four reconciliation exceptions', () async {
    final file = File('test/fixtures/financial_statement_test.csv');
    expect(await file.exists(), isTrue);
    final report = await DocumentAuditService().auditFile(file.path, 'financial_statement_test.csv');
    expect(report.format, 'CSV');
    expect(report.checkedRows, 1);
    expect(report.findings, hasLength(4));
    expect(report.findings.any((item) => item.contains('งบแสดงฐานะการเงินไม่สมดุล')), isTrue);
    expect(report.findings.any((item) => item.contains('กำไรสุทธิไม่ตรงกับรายได้หักค่าใช้จ่าย')), isTrue);
    expect(report.findings.any((item) => item.contains('เงินสดปลายงวดไม่สัมพันธ์')), isTrue);
    expect(report.findings.any((item) => item.contains('ส่วนของเจ้าของปลายงวดไม่สัมพันธ์')), isTrue);
  });
}
