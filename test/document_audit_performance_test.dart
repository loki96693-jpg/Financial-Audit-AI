import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:financial_audit_ai/document_audit_service.dart';

void main() {
  test('stress: audits 10,000 CSV statement rows without dropping records', () async {
    final file = File('${Directory.systemTemp.path}/audit_performance_10000.csv');
    const header = 'assets,liabilities,equity,revenue,expenses,net income,opening cash,net cash movement,closing cash,opening equity,equity movements,closing equity';
    const row = '150,50,100,200,100,100,20,5,25,80,20,100';
    final source = StringBuffer()..writeln(header);
    for (var i = 0; i < 10000; i++) {
      source.writeln(row);
    }
    await file.writeAsString(source.toString());
    addTearDown(() async { if (await file.exists()) await file.delete(); });

    final stopwatch = Stopwatch()..start();
    final report = await DocumentAuditService().auditFile(file.path, file.path.split('/').last);
    stopwatch.stop();

    // Keep the elapsed time as a CI benchmark signal, not a hard pass/fail
    // threshold: shared runners and device hardware have different speeds.
    // ignore: avoid_print
    print('PERF csv_rows=10000 elapsed_ms=${stopwatch.elapsedMilliseconds} '
        'checked_rows=${report.checkedRows} findings=${report.findings.length}');
    expect(report.checkedRows, 10000);
    expect(report.findings, isEmpty);
    expect(report.messages, isEmpty);
  });
}
