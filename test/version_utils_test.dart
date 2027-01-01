import 'package:flutter_test/flutter_test.dart';
import 'package:financial_audit_ai/version_utils.dart';

void main() {
  test('compares numeric version components', () {
    expect(compareAppVersions('2.10.0', '2.9.9'), greaterThan(0));
    expect(compareAppVersions('v2.2.0', '2.2.0'), 0);
    expect(compareAppVersions('2.2.1', '2.2.0'), greaterThan(0));
  });

  test('stable versions sort above prereleases', () {
    expect(compareAppVersions('2.2.0', '2.2.0-rc.1'), greaterThan(0));
    expect(compareAppVersions('2.2.0-beta.2', '2.2.0-beta.10'), lessThan(0));
  });

  test('ignores build metadata', () {
    expect(compareAppVersions('2.2.0+9', '2.2.0+2'), 0);
  });

  test('rejects malformed release tags', () {
    expect(() => compareAppVersions('release-latest', '2.1.0'), throwsFormatException);
  });
}
