import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/utils/date_helpers.dart';

void main() {
  final reference = DateTime(2026, 12, 31, 15, 30, 45);

  group('DateHelpers.startOfDay', () {
    test('strips time-of-day components in local time', () {
      final result = DateHelpers.startOfDay(DateTime(2026, 12, 31, 23, 59, 59));
      expect(result, DateTime(2026, 12, 31));
      expect(result.hour, 0);
      expect(result.minute, 0);
      expect(result.second, 0);
      expect(result.millisecond, 0);
    });
  });

  group('DateHelpers.isOverdue', () {
    test('returns true only for strictly earlier calendar days', () {
      expect(
        DateHelpers.isOverdue(DateTime(2026, 12, 30, 23, 59), reference: reference),
        isTrue,
      );
      expect(
        DateHelpers.isOverdue(DateTime(2026, 12, 31, 0, 1), reference: reference),
        isFalse,
      );
      expect(
        DateHelpers.isOverdue(DateTime(2027, 1, 1, 8, 0), reference: reference),
        isFalse,
      );
    });
  });

  group('DateHelpers.isDueToday', () {
    test('matches same calendar day regardless of hour', () {
      expect(
        DateHelpers.isDueToday(DateTime(2026, 12, 31, 0, 0), reference: reference),
        isTrue,
      );
      expect(
        DateHelpers.isDueToday(DateTime(2026, 12, 31, 23, 59), reference: reference),
        isTrue,
      );
      expect(
        DateHelpers.isDueToday(DateTime(2026, 12, 30, 23, 59), reference: reference),
        isFalse,
      );
      expect(
        DateHelpers.isDueToday(DateTime(2027, 1, 1, 0, 0), reference: reference),
        isFalse,
      );
    });
  });

  group('DateHelpers.daysLeft', () {
    test('computes signed whole-day differences accurately', () {
      expect(
        DateHelpers.daysLeft(DateTime(2026, 12, 28, 22, 0), reference: reference),
        -3,
      );
      expect(
        DateHelpers.daysLeft(DateTime(2026, 12, 30, 1, 0), reference: reference),
        -1,
      );
      expect(
        DateHelpers.daysLeft(DateTime(2026, 12, 31, 23, 59), reference: reference),
        0,
      );
      expect(
        DateHelpers.daysLeft(DateTime(2027, 1, 1, 0, 1), reference: reference),
        1,
      );
      expect(
        DateHelpers.daysLeft(DateTime(2027, 1, 5, 12, 0), reference: reference),
        5,
      );
    });
  });

  group('DateHelpers.formatDueLabel', () {
    test('formats overdue, today, tomorrow, near-term, and far-future labels', () {
      expect(
        DateHelpers.formatDueLabel(DateTime(2026, 12, 29), reference: reference),
        'Overdue by 2 days',
      );
      expect(
        DateHelpers.formatDueLabel(DateTime(2026, 12, 30), reference: reference),
        'Overdue by 1 day',
      );
      expect(
        DateHelpers.formatDueLabel(DateTime(2026, 12, 31), reference: reference),
        'Due today',
      );
      expect(
        DateHelpers.formatDueLabel(DateTime(2027, 1, 1), reference: reference),
        'Due tomorrow',
      );
      expect(
        DateHelpers.formatDueLabel(DateTime(2027, 1, 6), reference: reference),
        'Due in 6 days',
      );
      expect(
        DateHelpers.formatDueLabel(DateTime(2027, 1, 20), reference: reference),
        'Due 20 Jan 2027',
      );
      expect(
        DateHelpers.formatDueLabel(
          DateTime(2027, 1, 1),
          reference: reference,
          includeAbsoluteDate: true,
        ),
        'Due 1 Jan 2027',
      );
    });
  });
}
