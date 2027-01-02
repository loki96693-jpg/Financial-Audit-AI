import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:financial_audit_ai/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android app launches and displays the dashboard', (tester) async {
    await tester.pumpWidget(const FinancialAuditApp());
    await tester.pumpAndSettle();

    expect(find.text('Financial Audit AI 2.8.1'), findsOneWidget);
    expect(find.text('ศูนย์ควบคุมการตรวจสอบ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
