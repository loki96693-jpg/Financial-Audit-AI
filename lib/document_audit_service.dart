import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:excel/excel.dart';
import 'package:archive/archive.dart';
import 'package:xml/xml.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

import 'csv_audit_adapter.dart';
import 'csv_statement_parser.dart';

class DocumentAuditReport {
  const DocumentAuditReport({
    required this.fileName,
    required this.format,
    required this.checkedRows,
    required this.findings,
    required this.messages,
  });
  final String fileName;
  final String format;
  final int checkedRows;
  final List<String> findings;
  final List<String> messages;
}

class DocumentAuditService {
  final CsvFinancialStatementParser _csvParser = CsvFinancialStatementParser();

  /// Runs CPU-heavy document decoding away from Flutter's UI isolate.
  /// ML Kit image recognition stays on the main isolate because it uses
  /// platform channels.
  Future<DocumentAuditReport> auditFile(String path, String fileName) async {
    final extension = fileName.split('.').last.toLowerCase();
    if (extension == 'jpg' || extension == 'jpeg' || extension == 'png') {
      return _auditFileInternal(path, fileName);
    }
    return Isolate.run(
      () => DocumentAuditService()._auditFileInternal(path, fileName),
    );
  }

  Future<DocumentAuditReport> _auditFileInternal(String path, String fileName) async {
    final extension = fileName.split('.').last.toLowerCase();
    try {
      switch (extension) {
        case 'csv':
          return _auditCsv(await File(path).readAsString(encoding: utf8), fileName);
        case 'xlsx':
          return _auditExcel(await File(path).readAsBytes(), fileName);
        case 'xls':
          return DocumentAuditReport(fileName: fileName, format: 'XLS', checkedRows: 0,
            findings: const [], messages: const ['ยังไม่รองรับไฟล์ Excel รุ่นเก่า .xls กรุณาบันทึกเป็น .xlsx แล้วนำเข้าใหม่']);
        case 'pdf':
          return _auditPdf(await File(path).readAsBytes(), fileName);
        case 'txt':
          return _auditText(await File(path).readAsString(), fileName, 'TXT');
        case 'json':
          return _auditJson(await File(path).readAsString(), fileName);
        case 'xml':
          return _auditXml(await File(path).readAsString(), fileName);
        case 'docx':
          return _auditDocx(await File(path).readAsBytes(), fileName);
        case 'jpg':
        case 'jpeg':
        case 'png':
          return await _auditImage(path, fileName);
        default:
          return DocumentAuditReport(fileName: fileName, format: extension,
            checkedRows: 0, findings: const [], messages: const ['ไม่รองรับชนิดไฟล์นี้']);
      }
    } catch (error) {
      return DocumentAuditReport(fileName: fileName, format: extension,
        checkedRows: 0, findings: const [], messages: ['อ่านหรือประมวลผลไฟล์ไม่สำเร็จ: $error']);
    }
  }

  DocumentAuditReport _auditText(String source, String name, String format) {
    final values = <String, double>{};
    final messages = <String>[];
    _extractLabeledAmounts(source, values, messages, 'ข้อความ');
    return _auditExtracted(name, format, values, messages);
  }

  DocumentAuditReport _auditJson(String source, String name) {
    try {
      final decoded = jsonDecode(source);
      final text = StringBuffer();
      void flatten(Object? value, [String? key]) {
        if (value is Map) {
          for (final entry in value.entries) {
            flatten(entry.value, entry.key.toString());
          }
        } else if (value is List) {
          for (final item in value) {
            flatten(item, key);
          }
        } else if (key != null && value != null) {
          text.writeln('$key: $value');
        }
      }
      flatten(decoded);
      final values = <String, double>{};
      final messages = <String>[];
      _extractLabeledAmounts(text.toString(), values, messages, 'JSON');
      return _auditExtracted(name, 'JSON', values, messages);
    } catch (error) {
      return DocumentAuditReport(fileName: name, format: 'JSON', checkedRows: 0,
        findings: const [], messages: ['รูปแบบ JSON ไม่ถูกต้อง: $error']);
    }
  }

  DocumentAuditReport _auditXml(String source, String name) {
    try {
      final document = XmlDocument.parse(source);
      // Preserve each leaf element name with its text value so XML fields
      // such as <assets>150</assets> become a recognizable financial label.
      final text = document.descendants
          .whereType<XmlElement>()
          .where((element) => element.children.whereType<XmlElement>().isEmpty)
          .map((element) => '${element.name.local}: ${element.innerText.trim()}')
          .where((line) => !line.endsWith(':'))
          .join('\n');
      return _auditText(text, name, 'XML');
    } catch (error) {
      return DocumentAuditReport(fileName: name, format: 'XML', checkedRows: 0,
        findings: const [], messages: ['รูปแบบ XML ไม่ถูกต้อง: $error']);
    }
  }

  DocumentAuditReport _auditDocx(List<int> bytes, String name) {
    try {
      final archive = ZipDecoder().decodeBytes(bytes);
      final documentFile = archive.findFile('word/document.xml');
      if (documentFile == null) {
        return DocumentAuditReport(fileName: name, format: 'DOCX', checkedRows: 0,
          findings: const [], messages: const ['ไม่พบเนื้อหาเอกสาร Word']);
      }
      final xml = XmlDocument.parse(utf8.decode(documentFile.content as List<int>));
      final paragraphs = xml.findAllElements('w:p').map((paragraph) =>
        paragraph.descendants.whereType<XmlText>().map((node) => node.value).join())
        .where((line) => line.trim().isNotEmpty).join('\n');
      return _auditText(paragraphs, name, 'DOCX');
    } catch (error) {
      return DocumentAuditReport(fileName: name, format: 'DOCX', checkedRows: 0,
        findings: const [], messages: ['อ่านเอกสาร Word ไม่สำเร็จ: $error']);
    }
  }

  DocumentAuditReport _auditCsv(String source, String name) {
    final parsed = _csvParser.parse(source);
    final findings = <String>[];
    final messages = <String>[];
    var checked = 0;
    for (final row in parsed.rows) {
      try {
        final result = auditCsvStatementRow(row);
        checked++;
        for (final finding in result.findings) {
          findings.add('แถว ${row.sourceRow}: ${finding.title} — ${finding.detail}');
        }
      } catch (error) {
        messages.add(error.toString());
      }
    }
    if (parsed.unmappedHeaders.isNotEmpty) {
      messages.add('ข้ามคอลัมน์ที่ไม่รู้จัก: ${parsed.unmappedHeaders.join(', ')}');
    }
    if (parsed.rows.isEmpty) messages.add('ไม่พบแถวข้อมูล');
    return DocumentAuditReport(fileName: name, format: 'CSV', checkedRows: checked,
      findings: findings, messages: messages);
  }

  DocumentAuditReport _auditExcel(List<int> bytes, String name) {
    final workbook = Excel.decodeBytes(bytes);
    if (workbook.tables.isEmpty) {
      return DocumentAuditReport(fileName: name, format: 'Excel', checkedRows: 0,
        findings: const [], messages: const ['ไม่พบ worksheet ในไฟล์']);
    }
    final findings = <String>[];
    final messages = <String>[];
    var checked = 0;
    for (final sheet in workbook.tables.values) {
      if (sheet.rows.isEmpty) continue;
      final csv = StringBuffer();
      for (final row in sheet.rows) {
        csv.writeln(row.map((cell) => _csvCell(cell?.value?.toString() ?? '')).join(','));
      }
      try {
        final parsed = _csvParser.parse(csv.toString());
        for (final row in parsed.rows) {
          try {
            final result = auditCsvStatementRow(row);
            checked++;
            for (final finding in result.findings) {
              findings.add('${sheet.sheetName} แถว ${row.sourceRow}: ${finding.title} — ${finding.detail}');
            }
          } catch (error) {
            messages.add('${sheet.sheetName}: $error');
          }
        }
        if (parsed.unmappedHeaders.isNotEmpty) {
          messages.add('${sheet.sheetName}: ข้ามคอลัมน์ ${parsed.unmappedHeaders.join(', ')}');
        }
      } catch (error) {
        messages.add('${sheet.sheetName}: $error');
      }
    }
    return DocumentAuditReport(fileName: name, format: 'Excel', checkedRows: checked,
      findings: findings, messages: messages);
  }

  String _csvCell(String value) => '"${value.replaceAll('"', '""')}"';

  DocumentAuditReport _auditPdf(List<int> bytes, String name) {
    final document = PdfDocument(inputBytes: bytes);
    try {
      final extracted = <String, double>{};
      final messages = <String>[];
      for (var i = 0; i < document.pages.count; i++) {
        _extractLabeledAmounts(PdfTextExtractor(document).extractText(startPageIndex: i, endPageIndex: i), extracted, messages, 'หน้า ${i + 1}');
      }
      return _auditExtracted(name, 'PDF', extracted, messages);
    } finally {
      document.dispose();
    }
  }

  Future<DocumentAuditReport> _auditImage(String path, String name) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final recognized = await recognizer.processImage(InputImage.fromFilePath(path));
      final values = <String, double>{};
      final messages = <String>[];
      _extractLabeledAmounts(recognized.text, values, messages, 'ภาพ');
      messages.add('OCR รุ่นนี้อ่านอักษรละตินและตัวเลขเป็นหลัก; ข้อความภาษาไทยอาจอ่านไม่ครบ');
      return _auditExtracted(name, 'OCR', values, messages);
    } finally {
      await recognizer.close();
    }
  }

  String _normalizeLabel(String value) => value
      .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (match) => '${match[1]} ${match[2]}')
      .toLowerCase()
      .replaceAll(RegExp(r'[_-]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  void _extractLabeledAmounts(String text, Map<String, double> values,
      List<String> messages, String location) {
    const labels = <String, List<String>>{
      'assets': ['total assets', 'assets', 'สินทรัพย์รวม'],
      'liabilities': ['total liabilities', 'liabilities', 'หนี้สินรวม'],
      'equity': ['total equity', 'equity', 'ส่วนของเจ้าของ', 'ส่วนของผู้ถือหุ้น'],
      'revenue': ['total revenue', 'revenue', 'รายได้รวม'],
      'expenses': ['total expenses', 'expenses', 'ค่าใช้จ่ายรวม'],
      'netIncome': ['net income', 'profit for the year', 'กำไรสุทธิ'],
      'openingCash': ['opening cash', 'cash at beginning', 'เงินสดต้นงวด'],
      'netCashMovement': ['net cash movement', 'net change in cash', 'กระแสเงินสดสุทธิ'],
      'closingCash': ['closing cash', 'cash at end', 'เงินสดปลายงวด'],
      'openingEquity': ['opening equity', 'equity at beginning', 'ส่วนของเจ้าของต้นงวด'],
      'equityMovements': ['equity movements', 'changes in equity', 'รายการเคลื่อนไหวสุทธิ'],
      'closingEquity': ['closing equity', 'equity at end', 'ส่วนของเจ้าของปลายงวด'],
    };
    // Require a complete amount token: reject trailing garbage, malformed thousands separators,
    // and unbalanced accounting parentheses instead of silently truncating a value.
    final amountPattern = RegExp(
      r'^\s*[:=]?\s*(?:(?:฿|THB|USD|\$)\s*)?'
      r'(\(\s*\d+(?:,\d{3})*(?:\.\d+)?\s*\)|-?\d+(?:,\d{3})*(?:\.\d+)?)'
      r'(?:\s*(?:฿|THB|USD|\$))?\s*
    for (final line in const LineSplitter().convert(text)) {
      final separator = line.indexOf(RegExp(r'[:=]'));
      final rawLabel = separator >= 0 ? line.substring(0, separator) : line;
      final normalized = _normalizeLabel(rawLabel);
      if (normalized.isEmpty) continue;
      for (final entry in labels.entries) {
        final matched = entry.value.any((label) =>
            normalized == _normalizeLabel(label));
        if (!matched) continue;
        final amountText = separator >= 0 ? line.substring(separator + 1) : '';
        final match = amountPattern.firstMatch(amountText);
        if (match == null) {
          messages.add('$location: พบหัวข้อ ${entry.key} แต่ไม่พบจำนวนเงินในบรรทัด');
          break;
        }
        final raw = match.group(1)!.replaceAll(',', '');
        var amount = double.tryParse(raw.replaceAll('(', '').replaceAll(')', ''));
        if (amount != null && amount.isFinite) {
          if (raw.startsWith('(')) amount = -amount.abs();
          values[entry.key] = amount;
        }
        break;
      }
    }
  }

  DocumentAuditReport _auditExtracted(String name, String format,
      Map<String, double> values, List<String> messages) {
    final missing = csvAuditRequiredFields.where((field) => !values.containsKey(field)).toList();
    if (missing.isNotEmpty) {
      messages.add('ข้อมูลที่ดึงได้ไม่ครบสำหรับการกระทบยอด: ${missing.join(', ')}');
      return DocumentAuditReport(fileName: name, format: format, checkedRows: 0,
        findings: const [], messages: messages);
    }
    final result = auditCsvStatementRow(CsvStatementRow(sourceRow: 1, values: values));
    return DocumentAuditReport(fileName: name, format: format, checkedRows: 1,
      findings: result.findings.map((finding) => '${finding.title} — ${finding.detail}').toList(),
      messages: messages);
  }
}
,
      caseSensitive: false,
    );
    for (final line in const LineSplitter().convert(text)) {
      final separator = line.indexOf(RegExp(r'[:=]'));
      final rawLabel = separator >= 0 ? line.substring(0, separator) : line;
      final normalized = _normalizeLabel(rawLabel);
      if (normalized.isEmpty) continue;
      for (final entry in labels.entries) {
        final matched = entry.value.any((label) =>
            normalized == _normalizeLabel(label));
        if (!matched) continue;
        final amountText = separator >= 0 ? line.substring(separator + 1) : '';
        final match = amountPattern.firstMatch(amountText);
        if (match == null) {
          messages.add('$location: พบหัวข้อ ${entry.key} แต่ไม่พบจำนวนเงินในบรรทัด');
          break;
        }
        final raw = match.group(1)!.replaceAll(',', '');
        var amount = double.tryParse(raw.replaceAll('(', '').replaceAll(')', ''));
        if (amount != null && amount.isFinite) {
          if (raw.startsWith('(')) amount = -amount.abs();
          values[entry.key] = amount;
        }
        break;
      }
    }
  }

  DocumentAuditReport _auditExtracted(String name, String format,
      Map<String, double> values, List<String> messages) {
    final missing = csvAuditRequiredFields.where((field) => !values.containsKey(field)).toList();
    if (missing.isNotEmpty) {
      messages.add('ข้อมูลที่ดึงได้ไม่ครบสำหรับการกระทบยอด: ${missing.join(', ')}');
      return DocumentAuditReport(fileName: name, format: format, checkedRows: 0,
        findings: const [], messages: messages);
    }
    final result = auditCsvStatementRow(CsvStatementRow(sourceRow: 1, values: values));
    return DocumentAuditReport(fileName: name, format: format, checkedRows: 1,
      findings: result.findings.map((finding) => '${finding.title} — ${finding.detail}').toList(),
      messages: messages);
  }
}
