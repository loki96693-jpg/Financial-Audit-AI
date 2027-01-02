import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financial_audit_ai/main.dart';

void main() {
  testWidgets('shows Financial Audit AI dashboard on desktop layout', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FinancialAuditApp());
    await tester.pumpAndSettle();
    expect(find.text('Financial Audit AI 2.8.1'), findsOneWidget);
    expect(find.text('ศูนย์ควบคุมการตรวจสอบ'), findsOneWidget);
    expect(find.text('เริ่มตรวจสอบชุดงบการเงิน'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile navigation opens the audit screen without layout overflow', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FinancialAuditApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.tap(find.text('ตรวจสอบ'));
    await tester.pumpAndSettle();

    expect(find.text('กรอกยอดจากงบการเงินจริง ระบบตรวจสอบสมการพื้นฐานบนอุปกรณ์โดยไม่ต้องเชื่อมต่ออินเทอร์เน็ต'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('document intake screen opens and shows supported file picker', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FinancialAuditApp());
    await tester.tap(find.text('เอกสาร'));
    await tester.pumpAndSettle();
    expect(find.text('คลังเอกสาร'), findsOneWidget);
    expect(find.text('เลือกไฟล์เอกสาร'), findsOneWidget);
    expect(find.textContaining('นำเข้าเอกสารได้หลายรูปแบบ: PDF, Excel .xlsx, CSV, Word .docx, TXT, JSON, XML และภาพ JPG/PNG'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all bottom navigation destinations can be opened', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FinancialAuditApp());
    for (final label in ['เอกสาร', 'รายงาน', 'ตั้งค่า', 'ภาพรวม']) {
      await tester.tap(find.text(label).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
  testWidgets('offline audit form accepts values and displays missing-document findings', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FinancialAuditApp());
    await tester.tap(find.text('ตรวจสอบ'));
    await tester.pumpAndSettle();

    expect(find.text('ตัวเลขจากงบการเงิน'), findsOneWidget);
    await tester.ensureVisible(find.text('เริ่มตรวจสอบ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('เริ่มตรวจสอบ'));
    await tester.pumpAndSettle();

    expect(find.textContaining('ต้องตรวจสอบเพิ่มเติม'), findsOneWidget);
    expect(find.text('เอกสารงบการเงินไม่ครบ'), findsNWidgets(5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard create-audit action opens the audit form', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FinancialAuditApp());
    await tester.scrollUntilVisible(
      find.text('สร้างงานตรวจสอบ'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('สร้างงานตรวจสอบ'));
    await tester.pumpAndSettle();

    expect(find.text('ตัวเลขจากงบการเงิน'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('document intake and automatic audit are separate sections', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FinancialAuditApp());
    await tester.tap(find.text('เอกสาร'));
    await tester.pumpAndSettle();

    expect(find.text('เลือกไฟล์เอกสาร'), findsOneWidget);
    await tester.tap(find.text('ตรวจอัตโนมัติ'));
    await tester.pumpAndSettle();

    expect(find.text('ตรวจสอบอัตโนมัติทั้งชุด'), findsOneWidget);
    expect(find.text('เลือกไฟล์เอกสาร'), findsNothing);
    expect(find.textContaining('ส่วนนี้ใช้ประมวลผลไฟล์ที่เลือกไว้'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

}
