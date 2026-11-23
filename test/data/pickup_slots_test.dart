import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/pickup_slots.dart';

void main() {
  test('listPickupSlots: first slot in 30 minutes, rounded up', () {
    final slots = listPickupSlots(DateTime(2026, 11, 16, 10, 10));
    expect(slots.first, DateTime(2026, 11, 16, 11, 0));
    expect(slots.last, DateTime(2026, 11, 16, 20, 0));
    expect(slots.length, 19);
  });

  test('listPickupSlots: no rounding exactly on the half hour', () {
    final slots = listPickupSlots(DateTime(2026, 11, 16, 10, 0));
    expect(slots.first, DateTime(2026, 11, 16, 10, 30));
  });

  test('listPickupSlots: last slot of the day', () {
    final slots = listPickupSlots(DateTime(2026, 11, 16, 19, 20));
    expect(slots, [DateTime(2026, 11, 16, 20, 0)]);
  });

  test('listPickupSlots: late in the evening slots are for tomorrow', () {
    final slots = listPickupSlots(DateTime(2026, 11, 16, 19, 31));
    expect(slots.first, DateTime(2026, 11, 17, 8, 0));
    expect(slots.last, DateTime(2026, 11, 17, 20, 0));
    expect(slots.length, 25);
  });

  test('listPickupSlots: before opening slots start at 08:00', () {
    final slots = listPickupSlots(DateTime(2026, 11, 16, 6, 0));
    expect(slots.first, DateTime(2026, 11, 16, 8, 0));
    expect(slots.length, 25);
  });

  test('listPickupSlots: tomorrow across month boundary', () {
    final slots = listPickupSlots(DateTime(2026, 11, 30, 21, 0));
    expect(slots.first, DateTime(2026, 12, 1, 8, 0));
  });

  test('isBakeryOpen', () {
    expect(isBakeryOpen(DateTime(2026, 11, 16, 7, 59)), isFalse);
    expect(isBakeryOpen(DateTime(2026, 11, 16, 8, 0)), isTrue);
    expect(isBakeryOpen(DateTime(2026, 11, 16, 19, 59)), isTrue);
    expect(isBakeryOpen(DateTime(2026, 11, 16, 20, 0)), isFalse);
  });
}
