import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:financial_audit_ai/main.dart';

void main() {
  testWidgets('shows Financial Audit AI dashboard', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FinancialAuditApp());
    expect(find.text('Financial Audit AI 2.0'), findsOneWidget);
    expect(find.text('ศูนย์ควบคุมการตรวจสอบ'), findsOneWidget);
    expect(find.text('เริ่มตรวจสอบชุดงบการเงิน'), findsOneWidget);
  });
}
