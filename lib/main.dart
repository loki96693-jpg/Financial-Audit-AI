import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'audit_engine.dart';
import 'csv_statement_parser.dart';
import 'csv_audit_adapter.dart';
import 'version_utils.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

void main() => runApp(const FinancialAuditApp());

class FinancialAuditApp extends StatelessWidget {
  const FinancialAuditApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF10243A);
    return MaterialApp(
      title: 'Financial Audit AI 2.4',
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
  static const pages = ['ภาพรวม', 'ตรวจสอบ', 'เอกสาร', 'รายงาน', 'ตั้งค่า'];
  static const icons = [Icons.dashboard_outlined, Icons.fact_check_outlined, Icons.folder_open_outlined, Icons.assessment_outlined, Icons.settings_outlined];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    return Scaffold(
      appBar: AppBar(
        title: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.account_balance_outlined),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'Financial Audit AI 2.4',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ]),
        actions: [
          if (MediaQuery.sizeOf(context).width >= 520)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Chip(
                avatar: Icon(Icons.shield_outlined, size: 16),
                label: Text('Local Demo'),
              ),
            ),
        ],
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
    return _DashboardPage(onStartAudit: () => setState(() => selected = 1));
  }
}

class _DashboardPage extends StatelessWidget {
  const _DashboardPage({required this.onStartAudit});
  final VoidCallback onStartAudit;
  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(24), children: [
      Text('ศูนย์ควบคุมการตรวจสอบ', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      const Text('ภาพรวมสถานะการตรวจสอบและความเสี่ยงของชุดงบการเงิน'),
      const SizedBox(height: 22),
      LayoutBuilder(builder: (context, box) {
        final count = box.maxWidth > 900 ? 4 : box.maxWidth > 540 ? 2 : 1;
        return GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: count, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.8, children: const [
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
        FilledButton.icon(onPressed: onStartAudit, icon: const Icon(Icons.add), label: const Text('สร้างงานตรวจสอบ')),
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

class _AuditPage extends StatefulWidget {
  const _AuditPage();
  @override
  State<_AuditPage> createState() => _AuditPageState();
}

class _AuditPageState extends State<_AuditPage> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {
    for (final key in _fieldLabels.keys) key: TextEditingController(text: '0'),
  };
  final Set<String> _documents = <String>{};
  AuditResult? _result;

  static const _fieldLabels = <String, String>{
    'assets': 'สินทรัพย์รวม',
    'liabilities': 'หนี้สินรวม',
    'equity': 'ส่วนของเจ้าของ',
    'revenue': 'รายได้รวม',
    'expenses': 'ค่าใช้จ่ายรวม',
    'netIncome': 'กำไร (ขาดทุน) สุทธิ',
    'openingCash': 'เงินสดต้นงวด',
    'netCashMovement': 'กระแสเงินสดสุทธิ',
    'closingCash': 'เงินสดปลายงวด',
    'openingEquity': 'ส่วนของเจ้าของต้นงวด',
    'equityMovements': 'รายการเคลื่อนไหวสุทธิ',
    'closingEquity': 'ส่วนของเจ้าของปลายงวด',
  };

  @override
  void dispose() {
    for (final controller in _controllers.values) { controller.dispose(); }
    super.dispose();
  }

  void _runAudit() {
    if (!_formKey.currentState!.validate()) return;
    double value(String key) => double.parse(_controllers[key]!.text.trim());
    setState(() {
      _result = runFinancialAudit(FinancialAuditInput(
        assets: value('assets'), liabilities: value('liabilities'), equity: value('equity'),
        revenue: value('revenue'), expenses: value('expenses'), netIncome: value('netIncome'),
        openingCash: value('openingCash'), netCashMovement: value('netCashMovement'), closingCash: value('closingCash'),
        openingEquity: value('openingEquity'), equityMovements: value('equityMovements'), closingEquity: value('closingEquity'),
        documentsReceived: _documents,
      ));
    });
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    Text('ตรวจสอบงบการเงิน', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
    const SizedBox(height: 6),
    const Text('กรอกยอดจากงบการเงินจริง ระบบตรวจสอบสมการพื้นฐานบนอุปกรณ์โดยไม่ต้องเชื่อมต่ออินเทอร์เน็ต'),
    const SizedBox(height: 18),
    Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('ความครบถ้วนของเอกสาร', style: Theme.of(context).textTheme.titleMedium),
      for (final document in requiredFinancialDocuments)
        CheckboxListTile(contentPadding: EdgeInsets.zero, dense: true, value: _documents.contains(document), title: Text(document),
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (checked) => setState(() { if (checked == true) { _documents.add(document); } else { _documents.remove(document); } })),
    ]))),
    const SizedBox(height: 12),
    Form(key: _formKey, child: Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('ตัวเลขจากงบการเงิน', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 12),
      LayoutBuilder(builder: (context, constraints) {
        final width = constraints.maxWidth > 680 ? (constraints.maxWidth - 16) / 2 : constraints.maxWidth;
        return Wrap(spacing: 16, runSpacing: 12, children: [
          for (final entry in _fieldLabels.entries)
            SizedBox(width: width, child: TextFormField(controller: _controllers[entry.key],
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: InputDecoration(labelText: entry.value, border: const OutlineInputBorder()),
              validator: (text) { final number = double.tryParse((text ?? '').trim());
                if (number == null || !number.isFinite) return 'กรุณากรอกตัวเลขที่ถูกต้อง'; return null; })),
        ]);
      }),
      const SizedBox(height: 16),
      SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: _runAudit, icon: const Icon(Icons.fact_check_outlined), label: const Text('เริ่มตรวจสอบ'))),
    ])))),
    if (_result != null) ...[
      const SizedBox(height: 16),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(_result!.passed ? Icons.check_circle : Icons.warning_amber_rounded, color: _result!.passed ? Colors.green : Colors.orange),
          const SizedBox(width: 8), Expanded(child: Text(_result!.passed ? 'ไม่พบข้อผิดพลาดตามกฎที่ตรวจ' : 'ต้องตรวจสอบเพิ่มเติม ' + _result!.findings.length.toString() + ' รายการ',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)))]),
        Text('ดำเนินการตรวจสอบ ' + _result!.checksPerformed.toString() + ' รายการ'),
        const Divider(height: 24),
        for (final finding in _result!.findings)
          ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.error_outline, color: Colors.deepOrange),
            title: Text(finding.title),
            subtitle: Text(finding.detail + (finding.expected == null ? '' : '\nค่าที่ควรเป็น: ' + finding.expected.toString() + ' | ค่าที่พบ: ' + finding.actual.toString()) + '\nรหัส: ' + finding.code)),
        const Text('ข้อจำกัด: ตรวจสอบสมการพื้นฐานจากตัวเลขที่ผู้ใช้กรอก ไม่ใช่การตรวจเอกสารต้นฉบับหรือความเห็นผู้สอบบัญชี'),
      ]))),
    ],
  ]);
}
class _DocumentsPage extends StatefulWidget {
  const _DocumentsPage();
  @override
  State<_DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<_DocumentsPage> {
  final List<PlatformFile> _files = <PlatformFile>[];
  bool _picking = false;
  String? _error;
  final Map<String, CsvStatementParseResult> _csvResults = {};
  final Map<String, String> _csvErrors = {};
  final Map<String, List<AuditResult>> _csvAuditResults = {};
  final Map<String, String> _csvAuditErrors = {};
  bool _automaticRunning = false;
  String? _automaticSummary;

  Future<void> _runAutomaticAudit() async {
    if (_files.isEmpty || _automaticRunning) return;
    setState(() {
      _automaticRunning = true;
      _automaticSummary = null;
    });

    var csvPassed = 0;
    var csvFailed = 0;
    var unsupported = 0;
    final problems = <String>[];

    for (final file in List<PlatformFile>.from(_files)) {
      final extension = file.name.split('.').last.toLowerCase();
      if (extension != 'csv') {
        unsupported++;
        problems.add('${file.name}: ยังไม่รองรับการอ่านและตรวจเนื้อหาไฟล์อัตโนมัติ');
        continue;
      }

      await _analyzeCsv(file);
      if (!mounted) return;
      final parsed = _csvResults[file.name];
      if (parsed == null) {
        csvFailed++;
        problems.add('${file.name}: ${_csvErrors[file.name] ?? 'อ่านไฟล์ไม่สำเร็จ'}');
        continue;
      }
      try {
        final results = parsed.rows.map(auditCsvStatementRow).toList();
        _csvAuditResults[file.name] = results;
        _csvAuditErrors.remove(file.name);
        if (results.isEmpty) {
          csvFailed++;
          problems.add('${file.name}: ไม่พบแถวข้อมูลสำหรับตรวจสอบ');
        } else {
          csvPassed += results.where((result) => result.passed).length;
          csvFailed += results.where((result) => !result.passed).length;
        }
      } catch (error) {
        csvFailed++;
        _csvAuditResults.remove(file.name);
        _csvAuditErrors[file.name] = error.toString();
        problems.add('${file.name}: $error');
      }
    }

    if (!mounted) return;
    setState(() {
      _automaticSummary =
          'ตรวจสอบแถว CSV ผ่าน ${csvPassed} แถว • พบข้อยกเว้น/อ่านไม่สำเร็จ ${csvFailed} แถว • ไฟล์ชนิดอื่นที่ยังตรวจเนื้อหาไม่ได้ ${unsupported} ไฟล์'
          '${problems.isEmpty ? '' : '\n\nรายละเอียด:\n${problems.join('\n')}'}';
      _automaticRunning = false;
    });
  }

  Future<void> _analyzeCsv(PlatformFile file) async {
    setState(() { _csvErrors.remove(file.name); });
    try {
      final path = file.path;
      if (path == null) {
        throw const CsvStatementParseException('ไม่สามารถเข้าถึงตำแหน่งไฟล์บนอุปกรณ์ได้');
      }
      final source = await File(path).readAsString(encoding: utf8);
      final parsed = CsvFinancialStatementParser().parse(source);
      if (mounted) setState(() { _csvResults[file.name] = parsed; _csvErrors.remove(file.name); });
    } catch (error) {
      if (mounted) setState(() { _csvResults.remove(file.name); _csvErrors[file.name] = error.toString(); });
    }
  }

  void _auditCsv(String fileName) {
    final parsed = _csvResults[fileName];
    if (parsed == null) return;
    try {
      final results = parsed.rows.map(auditCsvStatementRow).toList();
      setState(() {
        _csvAuditResults[fileName] = results;
        _csvAuditErrors.remove(fileName);
      });
    } catch (error) {
      setState(() {
        _csvAuditResults.remove(fileName);
        _csvAuditErrors[fileName] = error.toString();
      });
    }
  }

  Future<void> _pickDocuments() async {
    setState(() { _picking = true; _error = null; });
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'xlsx', 'xls', 'csv', 'jpg', 'jpeg', 'png'],
        allowMultiple: true,
        withData: false,
      );
      if (result != null && mounted) {
        setState(() {
          for (final file in result.files) {
            if (!_files.any((existing) => existing.name == file.name && existing.size == file.size)) {
              _files.add(file);
            }
          }
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = 'เลือกไฟล์ไม่สำเร็จ: $error');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  String _sizeLabel(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  IconData _fileIcon(String name) {
    final ext = name.split('.').last.toLowerCase();
    if (ext == 'pdf') return Icons.picture_as_pdf_outlined;
    if (['xlsx', 'xls', 'csv'].contains(ext)) return Icons.table_chart_outlined;
    return Icons.image_outlined;
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    Text('คลังเอกสาร', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text('นำเข้าไฟล์ต้นฉบับเพื่อเตรียมจัดชุดเอกสารตรวจสอบ รองรับ PDF, Excel, CSV และภาพ JPG/PNG'),
    const SizedBox(height: 16),
    Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.drive_folder_upload_outlined, size: 42),
      const SizedBox(height: 8),
      Text('เพิ่มเอกสารงบการเงิน', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      const Text('เลือกได้หลายไฟล์จากอุปกรณ์ ระบบจะแสดงชื่อและขนาดไฟล์ในรายการนี้'),
      const SizedBox(height: 14),
      SizedBox(width: double.infinity, child: FilledButton.icon(
        onPressed: _picking ? null : _pickDocuments,
        icon: _picking ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.add),
        label: Text(_picking ? 'กำลังเปิดตัวเลือกไฟล์...' : 'เลือกไฟล์เอกสาร'),
      )),
      if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
    ]))),
    const SizedBox(height: 14),
    Row(children: [
      Expanded(child: Text('ไฟล์ที่เลือก (${_files.length})', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
      if (_files.isNotEmpty) TextButton.icon(onPressed: () => setState(_files.clear), icon: const Icon(Icons.delete_outline), label: const Text('ล้างรายการ')),
    ]),
    if (_files.isEmpty)
      const Card(child: Padding(padding: EdgeInsets.all(24), child: Center(child: Text('ยังไม่มีเอกสาร กรุณาเลือกไฟล์เพื่อเริ่มต้น'))))
    else
      Card(child: Column(children: [
        for (var i = 0; i < _files.length; i++) ...[
          ListTile(
            leading: Icon(_fileIcon(_files[i].name)),
            title: Text(_files[i].name, maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text('${_sizeLabel(_files[i].size)} • รอการประมวลผล'),
            trailing: IconButton(tooltip: 'นำออก', icon: const Icon(Icons.close), onPressed: () => setState(() { _csvResults.remove(_files[i].name); _csvErrors.remove(_files[i].name); _csvAuditResults.remove(_files[i].name); _csvAuditErrors.remove(_files[i].name); _files.removeAt(i); })),
          ),
          if (_files[i].name.toLowerCase().endsWith('.csv'))
            Padding(padding: const EdgeInsets.only(left: 72, right: 12, bottom: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              TextButton.icon(onPressed: () => _analyzeCsv(_files[i]), icon: const Icon(Icons.table_view_outlined), label: const Text('อ่านและตรวจรูปแบบ CSV')),
              if (_csvResults.containsKey(_files[i].name)) ...[
                Text('อ่านได้ ${_csvResults[_files[i].name]!.rows.length} แถว • จับคู่หัวคอลัมน์ได้ ${_csvResults[_files[i].name]!.rows.isEmpty ? 0 : _csvResults[_files[i].name]!.rows.first.values.length} รายการ', style: const TextStyle(color: Colors.green)),
                TextButton.icon(onPressed: () => _auditCsv(_files[i].name), icon: const Icon(Icons.fact_check_outlined), label: const Text('ตรวจสอบสมการบัญชีจาก CSV')),
              ],
              if (_csvAuditResults.containsKey(_files[i].name))
                for (var rowIndex = 0; rowIndex < _csvAuditResults[_files[i].name]!.length; rowIndex++)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      _csvAuditResults[_files[i].name]![rowIndex].passed
                        ? 'แถวข้อมูลที่ ${_csvResults[_files[i].name]!.rows[rowIndex].sourceRow}: ผ่านการกระทบยอด 4 รายการ'
                        : 'แถวข้อมูลที่ ${_csvResults[_files[i].name]!.rows[rowIndex].sourceRow}: พบ ${_csvAuditResults[_files[i].name]![rowIndex].findings.length} ข้อยกเว้น',
                      style: TextStyle(color: _csvAuditResults[_files[i].name]![rowIndex].passed ? Colors.green : Theme.of(context).colorScheme.error),
                    ),
                  ),
              if (_csvAuditErrors.containsKey(_files[i].name))
                Text(_csvAuditErrors[_files[i].name]!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              if (_csvErrors.containsKey(_files[i].name)) Text(_csvErrors[_files[i].name]!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ])),
          if (i != _files.length - 1) const Divider(height: 1),
        ],
      ])),
    const SizedBox(height: 12),
    SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: _files.isEmpty || _automaticRunning ? null : _runAutomaticAudit,
        icon: _automaticRunning
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.playlist_add_check_circle_outlined),
        label: Text(_automaticRunning ? 'กำลังตรวจสอบเอกสาร...' : 'ตรวจสอบอัตโนมัติทั้งชุด'),
      ),
    ),
    if (_automaticSummary != null)
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SelectableText(_automaticSummary!),
        ),
      ),
    const SizedBox(height: 12),
    const _SectionCard(title: 'สถานะความสามารถ', items: [
      'นำเข้าและแสดงรายการไฟล์จากอุปกรณ์: พร้อมใช้งาน',
      'ปุ่มตรวจสอบอัตโนมัติ: ประมวลผล CSV ที่รองรับในครั้งเดียว และแจ้งไฟล์ที่ยังไม่รองรับ',
      'อ่าน CSV และกระทบยอดสมการบัญชี 4 รายการ: ทดลองใช้งานได้',
      'อ่าน PDF/Excel และ OCR ภาพ: อยู่ระหว่างพัฒนา',
      'ดึงเลขหน้า บรรทัด และยอดเงินอัตโนมัติ: ยังไม่เปิดใช้งาน',
      'ไฟล์ที่เลือกยังไม่ถูกอัปโหลดหรือบันทึกถาวร',
    ]),
  ]);
}
class _ReportsPage extends StatelessWidget {
  const _ReportsPage();
  @override
  Widget build(BuildContext context) => const _SimplePage(icon: Icons.assessment_outlined, title: 'รายงานผลการตรวจสอบ', description: 'รายงานจะสรุปข้อยกเว้นและหลักฐานที่ตรวจสอบย้อนกลับได้', bullets: ['ระดับความเสี่ยงและประเภทข้อผิดพลาด', 'หน้าเอกสาร บรรทัด และจำนวนเงิน', 'ส่งออก PDF และ Excel ในระยะถัดไป']);
}
class _SettingsPage extends StatefulWidget {
  const _SettingsPage();
  @override
  State<_SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<_SettingsPage> {
  static const _releaseApi = 'https://api.github.com/repos/loki96693-jpg/Financial-Audit-AI/releases/latest';
  bool _checking = false;
  bool _downloading = false;
  String? _message;
  String? _downloadUrl;
  String? _latestVersion;
  String? _currentVersion;
  String? _releaseNotes;

  Future<void> _checkForUpdate() async {
    setState(() {
      _checking = true;
      _message = null;
      _downloadUrl = null;
      _latestVersion = null;
      _releaseNotes = null;
    });
    try {
      final info = await PackageInfo.fromPlatform();
      final response = await http.get(
        Uri.parse(_releaseApi),
        headers: {'Accept': 'application/vnd.github+json'},
      ).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw Exception('GitHub ตอบกลับ HTTP ${response.statusCode}');
      }
      final release = jsonDecode(response.body) as Map<String, dynamic>;
      final tag = (release['tag_name'] as String? ?? '').trim();
      final releaseUrl = release['html_url'] as String?;
      final releaseNotes = (release['body'] as String? ?? '').trim();
      final assets = (release['assets'] as List<dynamic>? ?? const []);
      String? apkUrl;
      for (final item in assets) {
        if (item is Map<String, dynamic>) {
          final name = item['name'] as String? ?? '';
          if (name.toLowerCase().endsWith('.apk')) {
            apkUrl = item['browser_download_url'] as String?;
            break;
          }
        }
      }
      final hasUpdate = tag.isNotEmpty && compareAppVersions(tag, info.version) > 0;
      if (!mounted) return;
      setState(() {
        _currentVersion = info.version;
        _latestVersion = tag;
        _downloadUrl = apkUrl;
        _releaseNotes = releaseNotes.isEmpty ? (releaseUrl ?? '') : releaseNotes;
        _message = hasUpdate
            ? (apkUrl == null ? 'พบเวอร์ชันใหม่ แต่ยังไม่มีไฟล์ APK ให้ดาวน์โหลด' : 'มีเวอร์ชันใหม่พร้อมดาวน์โหลด')
            : 'คุณใช้เวอร์ชันล่าสุดแล้ว';
      });
    } catch (error) {
      if (mounted) setState(() => _message = 'ตรวจสอบไม่สำเร็จ: $error');
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }


  Future<void> _downloadUpdate() async {
    final value = _downloadUrl;
    if (value == null || _downloading) return;
    setState(() {
      _downloading = true;
      _message = 'กำลังดาวน์โหลดไฟล์ติดตั้ง...';
    });
    try {
      final uri = Uri.tryParse(value);
      if (uri == null || uri.scheme != 'https' ||
          (uri.host != 'github.com' && uri.host != 'objects.githubusercontent.com')) {
        throw Exception('ลิงก์ดาวน์โหลดไม่ปลอดภัย');
      }
      final response = await http.get(uri).timeout(const Duration(minutes: 5));
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        throw Exception('ดาวน์โหลด APK ไม่สำเร็จ (HTTP ${response.statusCode})');
      }
      final directory = await getTemporaryDirectory();
      final apk = File('${directory.path}/financial-audit-ai-update.apk');
      await apk.writeAsBytes(response.bodyBytes, flush: true);
      if (!mounted) return;
      setState(() => _message = 'ดาวน์โหลดเสร็จแล้ว กำลังเปิดตัวติดตั้ง Android...');
      final result = await OpenFilex.open(apk.path);
      if (!mounted) return;
      setState(() {
        _message = result.message.isEmpty
            ? 'เปิดตัวติดตั้งแล้ว หาก Android ขออนุญาต ให้เปิด “ติดตั้งแอปที่ไม่รู้จัก” แล้วกดยืนยันติดตั้ง'
            : 'ตัวติดตั้ง: ${result.message}';
      });
    } catch (error) {
      if (mounted) setState(() => _message = 'อัปเดตไม่สำเร็จ: $error');
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('ตั้งค่าระบบ', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('แอปพลิเคชันสำหรับ Android'),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [
                Icon(Icons.system_update_alt, size: 26),
                SizedBox(width: 10),
                Expanded(child: Text('อัปเดตแอปพลิเคชัน', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
              ]),
              const SizedBox(height: 8),
              const Text('ตรวจสอบเวอร์ชันล่าสุดจาก GitHub Releases และดาวน์โหลดไฟล์ APK เมื่อต้องการอัปเดต'),
              const SizedBox(height: 12),
              if (_currentVersion != null) Text('เวอร์ชันที่ติดตั้ง: $_currentVersion'),
              if (_latestVersion != null) Text('เวอร์ชันล่าสุด: $_latestVersion'),
              if (_releaseNotes != null && _releaseNotes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text('รายละเอียดรุ่นใหม่', style: TextStyle(fontWeight: FontWeight.w600)),
                Text(_releaseNotes!, maxLines: 8, overflow: TextOverflow.ellipsis),
              ],
              if (_message != null) Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 8),
                child: Text(_message!, style: TextStyle(color: _downloadUrl == null ? Theme.of(context).colorScheme.onSurface : Colors.green.shade700)),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _checking ? null : _checkForUpdate,
                  icon: _checking
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.refresh),
                  label: Text(_checking ? 'กำลังตรวจสอบ...' : 'ตรวจสอบอัปเดต'),
                ),
              ),
              if (_downloadUrl != null) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _downloading ? null : _downloadUpdate,
                    icon: _downloading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.system_update),
                    label: Text(_downloading ? 'กำลังดาวน์โหลดและเตรียมติดตั้ง...' : 'ดาวน์โหลดและติดตั้งอัปเดต'),
                  ),
                ),
              ],
            ]),
          ),
        ),
        const SizedBox(height: 12),
        const _SectionCard(title: 'ข้อมูลแอป', items: [
          'แพลตฟอร์ม: Android เท่านั้น',
          'ไม่ต้องเข้าสู่ระบบ',
          'อัปเดตผ่าน GitHub Releases',
          'ปุ่มอัปเดตจะดาวน์โหลด APK และเปิดตัวติดตั้ง Android โดยให้ผู้ใช้ยืนยัน',
          'การอัปเดตทับแอปเดิมต้องใช้ใบรับรองลายเซ็นเดียวกันทุกเวอร์ชัน',
        ]),
      ],
    );
  }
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
