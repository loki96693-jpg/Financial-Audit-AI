/// Compares app versions such as 2.2.0, v2.2.0 and 2.2.0+3.
/// Build metadata is ignored; prereleases sort below the matching stable release.
int compareAppVersions(String left, String right) {
  final a = _parseVersion(left);
  final b = _parseVersion(right);
  for (var i = 0; i < 3; i++) {
    final comparison = a.core[i].compareTo(b.core[i]);
    if (comparison != 0) return comparison;
  }
  if (a.preRelease == null && b.preRelease == null) return 0;
  if (a.preRelease == null) return 1;
  if (b.preRelease == null) return -1;
  return _compareIdentifiers(a.preRelease!, b.preRelease!);
}

({List<int> core, String? preRelease}) _parseVersion(String value) {
  var normalized = value.trim().replaceFirst(RegExp(r'^v', caseSensitive: false), '');
  normalized = normalized.split('+').first;
  final match = RegExp(r'^(\d+)\.(\d+)\.(\d+)(?:-([0-9A-Za-z.-]+))?$').firstMatch(normalized);
  if (match == null) throw FormatException('Invalid app version: $value');
  return (
    core: [int.parse(match.group(1)!), int.parse(match.group(2)!), int.parse(match.group(3)!)],
    preRelease: match.group(4),
  );
}

int _compareIdentifiers(String left, String right) {
  final a = left.split('.');
  final b = right.split('.');
  for (var i = 0; i < (a.length > b.length ? a.length : b.length); i++) {
    if (i >= a.length) return -1;
    if (i >= b.length) return 1;
    final x = int.tryParse(a[i]);
    final y = int.tryParse(b[i]);
    if (x != null && y != null) {
      final comparison = x.compareTo(y);
      if (comparison != 0) return comparison;
    } else if (x != null) {
      return -1;
    } else if (y != null) {
      return 1;
    } else {
      final comparison = a[i].compareTo(b[i]);
      if (comparison != 0) return comparison;
    }
  }
  return 0;
}
