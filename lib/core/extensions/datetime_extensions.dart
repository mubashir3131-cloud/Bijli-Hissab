// lib/core/extensions/datetime_extensions.dart

extension DateTimeFormatting on DateTime {
  static const _months = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  static const _fullMonths = [
    '', 'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  /// "15 Jan 2024"
  String toFullDate() => '$day ${_months[month]} $year';

  /// "Jan 2024"
  String toMonthYear() => '${_months[month]} $year';

  /// "January 2024"
  String toFullMonthYear() => '${_fullMonths[month]} $year';

  /// "15/01/2024"
  String toPkDate() =>
      '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/$year';

  /// Days between two dates (absolute value)
  int daysUntil(DateTime other) => other.difference(this).inDays.abs();

  /// Whether this date is the same calendar day as [other]
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// Start of this calendar day
  DateTime get startOfDay => DateTime(year, month, day);

  /// End of this calendar day
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59);
}

extension DoubleFormatting on double {
  /// Formats as "Rs 1,234" or "Rs 12,345"
  String toPkrString() {
    final intPart = toStringAsFixed(0);
    if (intPart.length <= 3) return 'Rs $intPart';
    final buffer = StringBuffer();
    int count = 0;
    for (int i = intPart.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buffer.write(',');
      buffer.write(intPart[i]);
      count++;
    }
    return 'Rs ${buffer.toString().split('').reversed.join()}';
  }

  /// Formats as "123.5 units" or "1,234 units"
  String toUnitsString() {
    if (this >= 1000) {
      return '${(this / 1000).toStringAsFixed(1)}k units';
    }
    return '${toStringAsFixed(1)} units';
  }
}
