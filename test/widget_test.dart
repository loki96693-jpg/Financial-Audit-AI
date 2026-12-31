import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_web_mobile_starter/main.dart';

void main() {
  testWidgets('shows web and mobile starter features', (tester) async {
    await tester.pumpWidget(const CloudStarterApp());

    expect(find.text('Cloud Web + Mobile Starter'), findsOneWidget);
    expect(find.text('Web'), findsOneWidget);
    expect(find.text('Android'), findsOneWidget);
    expect(find.text('Cloud CI'), findsOneWidget);
  });
}
