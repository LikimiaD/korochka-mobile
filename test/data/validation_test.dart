import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/validation.dart';

void main() {
  test('normalizePhone', () {
    expect(normalizePhone('8 (900) 123-45-67'), '+79001234567');
    expect(normalizePhone('+7 900 123 45 67'), '+79001234567');
    expect(normalizePhone('79001234567'), '+79001234567');
  });

  test('normalizePhone: fewer than 11 digits', () {
    expect(normalizePhone(''), isNull);
    expect(normalizePhone('телефон'), isNull);
    expect(normalizePhone('9001234567'), isNull);
  });

  test('normalizePhone: more than 11 digits', () {
    expect(normalizePhone('890012345678'), isNull);
  });

  test('normalizePhone: first digit is neither 7 nor 8', () {
    expect(normalizePhone('19001234567'), isNull);
  });

  test('isValidName', () {
    expect(isValidName(' Ян '), isTrue);
    expect(isValidName('Лики'), isTrue);
    expect(isValidName(' А '), isFalse);
    expect(isValidName('   '), isFalse);
  });

  test('isValidPassword', () {
    expect(isValidPassword('1234'), isTrue);
    expect(isValidPassword('admin'), isTrue);
    expect(isValidPassword('123'), isFalse);
    expect(isValidPassword(''), isFalse);
  });

  test('isValidReviewText', () {
    expect(isValidReviewText(''), isFalse);
    expect(isValidReviewText(' ок '), isFalse);
    expect(isValidReviewText('Да!'), isTrue);
  });
}
