/// Lightweight, dependency-free CSV reader for financial statement exports.
///
/// The parser deliberately does not infer accounting meaning from arbitrary
/// descriptions. It maps only recognized column headers and reports invalid
/// numeric cells with their source row and column.
class CsvStatementParseException implements Exception {
  const CsvStatementParseException(this.message);
  final String message;
  @override
  String toString() => message;
}

class CsvStatementRow {
  const CsvStatementRow({required this.sourceRow, required this.values});
  final int sourceRow;
  final Map<String, double> values;
}

class CsvStatementParseResult {
  const CsvStatementParseResult({
    required this.headers,
    required this.rows,
    required this.unmappedHeaders,
  });
  final List<String> headers;
  final List<CsvStatementRow> rows;
  final List<String> unmappedHeaders;
}

class CsvFinancialStatementParser {
  static const Map<String, List<String>> _aliases = {
    'assets': ['assets', 'total assets', 'สินทรัพย์รวม', 'รวมสินทรัพย์'],
    'liabilities': ['liabilities', 'total liabilities', 'หนี้สินรวม', 'รวมหนี้สิน'],
    'equity': ['equity', 'total equity', 'ส่วนของเจ้าของ', 'ส่วนของผู้ถือหุ้น'],
    'revenue': ['revenue', 'total revenue', 'รายได้รวม', 'รวมรายได้'],
    'expenses': ['expenses', 'total expenses', 'ค่าใช้จ่ายรวม', 'รวมค่าใช้จ่าย'],
    'netIncome': ['net income', 'profit for the year', 'กำไรสุทธิ', 'กำไร (ขาดทุน) สุทธิ'],
    'openingCash': ['opening cash', 'cash at beginning', 'เงินสดต้นงวด'],
    'netCashMovement': ['net cash movement', 'net change in cash', 'กระแสเงินสดสุทธิ'],
    'closingCash': ['closing cash', 'cash at end', 'เงินสดปลายงวด'],
    'openingEquity': ['opening equity', 'equity at beginning', 'ส่วนของเจ้าของต้นงวด'],
    'equityMovements': ['equity movements', 'changes in equity', 'รายการเคลื่อนไหวสุทธิ'],
    'closingEquity': ['closing equity', 'equity at end', 'ส่วนของเจ้าของปลายงวด'],
  };

  CsvStatementParseResult parse(String source) {
    final records = _decode(source.replaceFirst('\uFEFF', ''));
    if (records.isEmpty) {
      throw const CsvStatementParseException('ไฟล์ CSV ไม่มีข้อมูล');
    }
    final headers = records.first.map((value) => value.trim()).toList();
    if (headers.isEmpty || headers.every((value) => value.isEmpty)) {
      throw const CsvStatementParseException('ไม่พบหัวคอลัมน์ในไฟล์ CSV');
    }

    final mapped = <int, String>{};
    final unmapped = <String>[];
    for (var index = 0; index < headers.length; index++) {
      final normalized = _normalize(headers[index]);
      String? key;
      for (final entry in _aliases.entries) {
        if (entry.value.any((alias) => _normalize(alias) == normalized)) {
          key = entry.key;
          break;
        }
      }
      if (key == null) {
        if (headers[index].isNotEmpty) unmapped.add(headers[index]);
      } else if (mapped.values.contains(key)) {
        throw CsvStatementParseException('พบหัวคอลัมน์ซ้ำสำหรับรายการ $key');
      } else {
        mapped[index] = key;
      }
    }
    if (mapped.isEmpty) {
      throw const CsvStatementParseException(
        'ไม่พบหัวคอลัมน์ยอดเงินที่รองรับ กรุณาใช้ชื่อคอลัมน์ภาษาไทยหรืออังกฤษตามคู่มือ',
      );
    }

    final rows = <CsvStatementRow>[];
    for (var rowIndex = 1; rowIndex < records.length; rowIndex++) {
      final cells = records[rowIndex];
      if (cells.every((cell) => cell.trim().isEmpty)) continue;
      if (cells.length != headers.length) {
        throw CsvStatementParseException(
          'แถวที่ ${rowIndex + 1} มี ${cells.length} คอลัมน์ แต่หัวตารางมี ${headers.length} คอลัมน์',
        );
      }
      final values = <String, double>{};
      for (final entry in mapped.entries) {
        final raw = cells[entry.key].trim();
        if (raw.isEmpty) continue;
        final number = _parseAmount(raw);
        if (number == null || !number.isFinite) {
          throw CsvStatementParseException(
            'ยอดเงินไม่ถูกต้องที่แถว ${rowIndex + 1}, คอลัมน์ "${headers[entry.key]}": "$raw"',
          );
        }
        values[entry.value] = number;
      }
      if (values.isNotEmpty) {
        rows.add(CsvStatementRow(sourceRow: rowIndex + 1, values: values));
      }
    }
    return CsvStatementParseResult(
      headers: headers,
      rows: rows,
      unmappedHeaders: unmapped,
    );
  }

  String _normalize(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[_-]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ');

  double? _parseAmount(String value) {
    var cleaned = value.trim().replaceAll(',', '').replaceAll(RegExp(r'\s+'), '');
    var negative = false;
    if (cleaned.startsWith('(') && cleaned.endsWith(')')) {
      negative = true;
      cleaned = cleaned.substring(1, cleaned.length - 1);
    }
    // Currency markers are accepted only at the edges; arbitrary text is rejected.
    cleaned = cleaned.replaceFirst(RegExp(r'^(?:฿|THB|USD|\$)', caseSensitive: false), '');
    cleaned = cleaned.replaceFirst(RegExp(r'(?:฿|THB|USD|\$)$', caseSensitive: false), '');
    if (cleaned.startsWith('-')) {
      negative = !negative;
      cleaned = cleaned.substring(1);
    }
    if (!RegExp(r'^\d+(?:\.\d+)?$').hasMatch(cleaned)) return null;
    final amount = double.tryParse(cleaned);
    if (amount == null || !amount.isFinite) return null;
    return negative ? -amount.abs() : amount;
  }

  List<List<String>> _decode(String source) {
    final rows = <List<String>>[];
    var row = <String>[];
    final cell = StringBuffer();
    var quoted = false;
    for (var i = 0; i < source.length; i++) {
      final char = source[i];
      if (char == '"') {
        if (quoted && i + 1 < source.length && source[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = !quoted;
        }
      } else if (char == ',' && !quoted) {
        row.add(cell.toString());
        cell.clear();
      } else if ((char == '\n' || char == '\r') && !quoted) {
        if (char == '\r' && i + 1 < source.length && source[i + 1] == '\n') i++;
        row.add(cell.toString());
        cell.clear();
        rows.add(row);
        row = <String>[];
      } else {
        cell.write(char);
      }
    }
    if (quoted) {
      throw const CsvStatementParseException('เครื่องหมายอัญประกาศในไฟล์ CSV ไม่ครบคู่');
    }
    if (cell.isNotEmpty || row.isNotEmpty) {
      row.add(cell.toString());
      rows.add(row);
    }
    return rows;
  }
}
, caseSensitive: false), '');
    if (cleaned.startsWith('-')) {
      negative = !negative;
      cleaned = cleaned.substring(1);
    }
    if (!RegExp(r'^\d+(?:\.\d+)?

  List<List<String>> _decode(String source) {
    final rows = <List<String>>[];
    var row = <String>[];
    final cell = StringBuffer();
    var quoted = false;
    for (var i = 0; i < source.length; i++) {
      final char = source[i];
      if (char == '"') {
        if (quoted && i + 1 < source.length && source[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = !quoted;
        }
      } else if (char == ',' && !quoted) {
        row.add(cell.toString());
        cell.clear();
      } else if ((char == '\n' || char == '\r') && !quoted) {
        if (char == '\r' && i + 1 < source.length && source[i + 1] == '\n') i++;
        row.add(cell.toString());
        cell.clear();
        rows.add(row);
        row = <String>[];
      } else {
        cell.write(char);
      }
    }
    if (quoted) {
      throw const CsvStatementParseException('เครื่องหมายอัญประกาศในไฟล์ CSV ไม่ครบคู่');
    }
    if (cell.isNotEmpty || row.isNotEmpty) {
      row.add(cell.toString());
      rows.add(row);
    }
    return rows;
  }
}
).hasMatch(cleaned)) return null;
    final amount = double.tryParse(cleaned);
    if (amount == null || !amount.isFinite) return null;
    return negative ? -amount.abs() : amount;
  }

  List<List<String>> _decode(String source) {
    final rows = <List<String>>[];
    var row = <String>[];
    final cell = StringBuffer();
    var quoted = false;
    for (var i = 0; i < source.length; i++) {
      final char = source[i];
      if (char == '"') {
        if (quoted && i + 1 < source.length && source[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = !quoted;
        }
      } else if (char == ',' && !quoted) {
        row.add(cell.toString());
        cell.clear();
      } else if ((char == '\n' || char == '\r') && !quoted) {
        if (char == '\r' && i + 1 < source.length && source[i + 1] == '\n') i++;
        row.add(cell.toString());
        cell.clear();
        rows.add(row);
        row = <String>[];
      } else {
        cell.write(char);
      }
    }
    if (quoted) {
      throw const CsvStatementParseException('เครื่องหมายอัญประกาศในไฟล์ CSV ไม่ครบคู่');
    }
    if (cell.isNotEmpty || row.isNotEmpty) {
      row.add(cell.toString());
      rows.add(row);
    }
    return rows;
  }
}
