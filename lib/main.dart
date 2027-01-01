import 'package:flutter/material.dart';

void main() => runApp(const FinancialAuditApp());

class FinancialAuditApp extends StatelessWidget {
  const FinancialAuditApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF10243A);
    return MaterialApp(
      title: 'Financial Audit AI 2.0',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B87)),
        scaffoldBackgroundColor: const Color(0xFFF4F7FA),
        appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: navy),
        cardTheme: CardThemeData(color: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
      ),
      home: const AuditHomePage(),
    );
  }
}

class AuditHomePage extends StatefulWidget {
  const AuditHomePage({super.key});
  @override
  State<AuditHomePage> createState() => _AuditHomePageState();
}

class _AuditHomePageState extends State<AuditHomePage> {
  int selected = 0;
  static const pages = ['ภาพรวม', 'ตรวจสอบงบการเงิน', 'เอกสาร', 'รายงาน', 'ตั้งค่า'];
  static const icons = [Icons.dashboard_outlined, Icons.fact_check_outlined, Icons.folder_open_outlined, Icons.assessment_outlined, Icons.settings_outlined];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [Icon(Icons.account_balance_outlined), SizedBox(width: 10), Text('Financial Audit AI 2.0', style: TextStyle(fontWeight: FontWeight.w700))]),
        actions: [Padding(padding: const EdgeInsets.only(right: 16), child: Chip(avatar: const Icon(Icons.shield_outlined, size: 16), label: const Text('Local Demo')))],
      ),
      body: Row(children: [
        if (wide) NavigationRail(
          selectedIndex: selected,
          onDestinationSelected: (value) => setState(() => selected = value),
          labelType: NavigationRailLabelType.all,
          destinations: [for (var i = 0; i < pages.length; i++) NavigationRailDestination(icon: Icon(icons[i]), label: Text(pages[i]))],
        ),
        Expanded(child: _page()),
      ]),
      bottomNavigationBar: wide ? null : NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (value) => setState(() => selected = value),
        destinations: [for (var i = 0; i < pages.length; i++) NavigationDestination(icon: Icon(icons[i]), label: pages[i])],
      ),
    );
  }

  Widget _page() {
    if (selected == 1) return const _AuditPage();
    if (selected == 2) return const _DocumentsPage();
    if (selected == 3) return const _ReportsPage();
    if (selected == 4) return const _SettingsPage();
    return const _DashboardPage();
  }
}

class _DashboardPage extends StatelessWidget {
  const _DashboardPage();
  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(24), children: [
      Text('ศูนย์ควบคุมการตรวจสอบ', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      const Text('ภาพรวมสถานะการตรวจสอบและความเสี่ยงของชุดงบการเงิน'),
      const SizedBox(height: 22),
      LayoutBuilder(builder: (context, box) {
        final count = box.maxWidth > 900 ? 4 : box.maxWidth > 540 ? 2 : 1;
        return GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: count, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 2.3, children: const [
          _MetricCard(label: 'ชุดงานตรวจสอบ', value: '0', icon: Icons.folder_copy_outlined, color: Color(0xFF176B87)),
          _MetricCard(label: 'ข้อยกเว้นที่พบ', value: '0', icon: Icons.warning_amber_rounded, color: Color(0xFFB7791F)),
          _MetricCard(label: 'งบที่ยังไม่ครบ', value: '0', icon: Icons.description_outlined, color: Color(0xFF64748B)),
          _MetricCard(label: 'สถานะระบบ', value: 'พร้อมเริ่ม', icon: Icons.verified_outlined, color: Color(0xFF27845A)),
        ]);
      }),
      const SizedBox(height: 22),
      Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('เริ่มตรวจสอบชุดงบการเงิน', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('นำเข้าข้อมูลงบการเงินและบัญชีแยกประเภท จากนั้นระบบจะตรวจสอบสมการบัญชี ความครบถ้วน และรายการผิดปกติ'),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.add), label: const Text('สร้างงานตรวจสอบ')),
      ]))),
      const SizedBox(height: 16),
      const _SectionCard(title: 'ขอบเขตการตรวจสอบที่วางไว้', items: [
        'งบแสดงฐานะการเงิน — สินทรัพย์ = หนี้สิน + ส่วนของเจ้าของ',
        'งบกำไรขาดทุน — รายได้ ค่าใช้จ่าย และกำไรสุทธิ',
        'งบกระแสเงินสด — เงินสดต้นงวดและปลายงวด',
        'งบแสดงการเปลี่ยนแปลงส่วนของเจ้าของ',
        'หมายเหตุประกอบงบการเงินและการกระทบยอดกับบัญชีแยกประเภท',
      ]),
      const SizedBox(height: 12),
      const Text('หมายเหตุ: หน้าจอนี้เป็นรุ่นเริ่มต้น ข้อมูลตัวเลขจะไม่ถูกสร้างขึ้นเอง และยังไม่ใช่ผลการตรวจสอบจริง'),
    ]);
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value, required this.icon, required this.color});
  final String label, value;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
    CircleAvatar(backgroundColor: color.withValues(alpha: .12), child: Icon(icon, color: color)),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 4),
      Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
    ])),
  ])));
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.items});
  final String title;
  final List<String> items;
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    for (final item in items) Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.check_circle_outline, size: 18, color: Color(0xFF27845A)), const SizedBox(width: 9), Expanded(child: Text(item))])),
  ])));
}

class _AuditPage extends StatelessWidget {
  const _AuditPage();
  @override
  Widget build(BuildContext context) => const _SimplePage(icon: Icons.fact_check_outlined, title: 'ตรวจสอบงบการเงิน', description: 'ขั้นตอนถัดไปจะเชื่อมต่อ Audit API เพื่อทดสอบสมการบัญชีและกฎตรวจสอบของงบทั้งชุด', bullets: ['ตรวจสอบความสมดุลของงบแสดงฐานะการเงิน', 'ตรวจสอบกำไรสุทธิและการเชื่อมโยงระหว่างงบ', 'ตรวจสอบงบกระแสเงินสดและส่วนของเจ้าของ', 'ติดตามข้อยกเว้นพร้อมที่มาของข้อมูล']);
}
class _DocumentsPage extends StatelessWidget {
  const _DocumentsPage();
  @override
  Widget build(BuildContext context) => const _SimplePage(icon: Icons.folder_open_outlined, title: 'คลังเอกสาร', description: 'เตรียมรองรับการนำเข้าไฟล์ PDF, XLSX, CSV และภาพเอกสาร', bullets: ['จัดเก็บไฟล์ตามรอบบัญชีและกิจการ', 'ติดตามสถานะการอ่านและดึงข้อมูล', 'เก็บเลขหน้าและตำแหน่งบรรทัดเพื่ออ้างอิง']);
}
class _ReportsPage extends StatelessWidget {
  const _ReportsPage();
  @override
  Widget build(BuildContext context) => const _SimplePage(icon: Icons.assessment_outlined, title: 'รายงานผลการตรวจสอบ', description: 'รายงานจะสรุปข้อยกเว้นและหลักฐานที่ตรวจสอบย้อนกลับได้', bullets: ['ระดับความเสี่ยงและประเภทข้อผิดพลาด', 'หน้าเอกสาร บรรทัด และจำนวนเงิน', 'ส่งออก PDF และ Excel ในระยะถัดไป']);
}
class _SettingsPage extends StatelessWidget {
  const _SettingsPage();
  @override
  Widget build(BuildContext context) => const _SimplePage(icon: Icons.settings_outlined, title: 'ตั้งค่าระบบ', description: 'การตั้งค่าการเชื่อมต่อและนโยบายความปลอดภัย', bullets: ['กำหนด URL ของ Backend API', 'กำหนดสิทธิ์ผู้ใช้งานและบทบาท', 'จัดการนโยบายเก็บรักษาเอกสาร']);
}
class _SimplePage extends StatelessWidget {
  const _SimplePage({required this.icon, required this.title, required this.description, required this.bullets});
  final IconData icon;
  final String title, description;
  final List<String> bullets;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(24), children: [
    Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
    const SizedBox(height: 12),
    Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    Text(description),
    const SizedBox(height: 20),
    _SectionCard(title: 'ความสามารถในแผนพัฒนา', items: bullets),
  ]);
}
