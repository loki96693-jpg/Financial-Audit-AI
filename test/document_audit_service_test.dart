import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:financial_audit_ai/document_audit_service.dart';

void main() {
  test('audits an imported CSV and reports row-level findings', () async {
    final file = File('\${Directory.systemTemp.path}/audit_service_test.csv');
    await file.writeAsString(
      'assets,liabilities,equity,revenue,expenses,net income,opening cash,net cash movement,closing cash,opening equity,equity movements,closing equity\\n'
      '151,50,100,200,100,99,20,5,26,80,20,101\\n'
      '150,50,100,200,100,100,20,5,25,80,20,100',
    );
    addTearDown(() async { if (await file.exists()) await file.delete(); });
    final report = await DocumentAuditService().auditFile(file.path, 'sample.csv');
    expect(report.checkedRows, 2);
    expect(report.findings, isNotEmpty);
    expect(report.findings.any((item) => item.contains('แถว 2')), isTrue);
  });

  test('does not classify incomplete CSV rows as passed', () async {
    final file = File('\${Directory.systemTemp.path}/audit_service_incomplete.csv');
    await file.writeAsString('assets,revenue\\n100,200');
    addTearDown(() async { if (await file.exists()) await file.delete(); });
    final report = await DocumentAuditService().auditFile(file.path, 'incomplete.csv');
    expect(report.checkedRows, 0);
    expect(report.messages, isNotEmpty);
  });
}
