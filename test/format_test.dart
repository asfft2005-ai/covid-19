import 'package:flutter_test/flutter_test.dart';
import 'package:test123/utils/format.dart';

void main() {
  test('formatCount adds thousands separators', () {
    expect(formatCount(0), '0');
    expect(formatCount(999), '999');
    expect(formatCount(1000), '1,000');
    expect(formatCount(21118494), '21,118,494');
    expect(formatCount(-1234567), '-1,234,567');
  });
}
