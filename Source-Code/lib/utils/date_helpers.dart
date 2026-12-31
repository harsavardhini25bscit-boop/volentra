/// Date and due-date calculation utilities for Volentra volunteer scheduling.
///
/// All functions normalize inputs to the local calendar day (00:00:00) so
/// comparisons are immune to time-of-day offsets and UTC/local mismatches.
/// Each helper accepts an optional [reference] date to keep unit tests and UI
/// previews deterministic.
abstract final class DateHelpers {
  static const List<String> _shortMonths = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Returns a new [DateTime] representing the start of the local calendar day
  /// (`00:00:00.000`) for [date].
  ///
  /// Example:
  /// ```dart
  /// final start = DateHelpers.startOfDay(DateTime(2026, 12, 31, 15, 45));
  /// // DateTime(2026, 12, 31, 0, 0)
  /// ```
  static DateTime startOfDay(DateTime date) {
    final local = date.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Returns `true` if [dueDate] falls on a calendar day strictly before
  /// [reference] (defaulting to [DateTime.now]).
  ///
  /// Dates occurring later today return `false`; use [isDueToday] to detect
  /// same-day deadlines.
  static bool isOverdue(DateTime dueDate, {DateTime? reference}) {
    final due = startOfDay(dueDate);
    final today = startOfDay(reference ?? DateTime.now());
    return due.isBefore(today);
  }

  /// Returns `true` if [dueDate] falls on the same local calendar day as
  /// [reference] (defaulting to [DateTime.now]).
  static bool isDueToday(DateTime dueDate, {DateTime? reference}) {
    final due = startOfDay(dueDate);
    final today = startOfDay(reference ?? DateTime.now());
    return due.year == today.year &&
        due.month == today.month &&
        due.day == today.day;
  }

  /// Returns the signed number of whole calendar days from [reference]
  /// (defaulting to [DateTime.now]) until [dueDate].
  ///
  /// * Positive values indicate future dates (e.g., `1` for tomorrow).
  /// * `0` indicates [dueDate] is due today.
  /// * Negative values indicate overdue dates (e.g., `-2` for 2 days ago).
  ///
  /// Uses UTC midnights for the subtraction so Daylight Saving Time transitions
  /// never skew the day count by an hour.
  static int daysLeft(DateTime dueDate, {DateTime? reference}) {
    final dueLocal = startOfDay(dueDate);
    final todayLocal = startOfDay(reference ?? DateTime.now());
    final dueUtc = DateTime.utc(dueLocal.year, dueLocal.month, dueLocal.day);
    final todayUtc = DateTime.utc(
      todayLocal.year,
      todayLocal.month,
      todayLocal.day,
    );
    return dueUtc.difference(todayUtc).inDays;
  }

  /// Formats a human-readable relative due-date label for [dueDate] compared
  /// against [reference] (defaulting to [DateTime.now]).
  ///
  /// Examples:
  /// * `-2` days -> `'Overdue by 2 days'`
  /// * `-1` day  -> `'Overdue by 1 day'`
  /// * `0` days  -> `'Due today'`
  /// * `1` day   -> `'Due tomorrow'`
  /// * `3` days  -> `'Due in 3 days'`
  /// * `> 14` days -> `'Due 15 Jan 2027'` (or passes [includeAbsoluteDate] to
  ///   always display the formatted short calendar date).
  static String formatDueLabel(
    DateTime dueDate, {
    DateTime? reference,
    bool includeAbsoluteDate = false,
  }) {
    final remaining = daysLeft(dueDate, reference: reference);
    final due = startOfDay(dueDate);
    final shortDate = '${due.day} ${_shortMonths[due.month - 1]} ${due.year}';

    if (includeAbsoluteDate) {
      return 'Due $shortDate';
    }

    if (remaining < -1) {
      return 'Overdue by ${remaining.abs()} days';
    }
    if (remaining == -1) {
      return 'Overdue by 1 day';
    }
    if (remaining == 0) {
      return 'Due today';
    }
    if (remaining == 1) {
      return 'Due tomorrow';
    }
    if (remaining <= 14) {
      return 'Due in $remaining days';
    }
    return 'Due $shortDate';
  }
}
