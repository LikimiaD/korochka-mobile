import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/format/rating.dart';

void main() {
  test('formatRating', () {
    expect(formatRating(4.666), '4,7');
    expect(formatRating(5.0), '5,0');
    expect(formatRating(4.5), '4,5');
  });
}
