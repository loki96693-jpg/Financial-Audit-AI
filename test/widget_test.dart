import 'package:flutter_test/flutter_test.dart';
import 'package:financial_audit_ai/main.dart';

void main() {
  testWidgets('shows Financial Audit AI dashboard', (tester) async {
    await tester.view.setPhysicalSize(const Size(1200, 900));
    await tester.view.setDevicePixelRatio(1);
    await tester.pumpWidget(const FinancialAuditApp());
    expect(find.text('Financial Audit AI 2.0'), findsOneWidget);
    expect(find.text('ศูนย์ควบคุมการตรวจสอบ'), findsOneWidget);
    expect(find.text('เริ่มตรวจสอบชุดงบการเงิน'), findsOneWidget);
    await tester.view.resetPhysicalSize();
    await tester.view.resetDevicePixelRatio();
  });
}
