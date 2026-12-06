import 'package:intl/intl.dart';

/// Formatting helpers for PKR currency and timestamps.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _wholeFormat = NumberFormat('#,##0', 'en_US');
  static final NumberFormat _decimalFormat = NumberFormat('#,##0.00', 'en_US');

  /// Formats [amount] as `Rs. 1,250` for whole numbers or `Rs. 1,250.50` when decimals exist.
  static String formatPKR(num amount) {
    final isWhole = amount % 1 == 0;
    final formatted = isWhole
        ? _wholeFormat.format(amount.round())
        : _decimalFormat.format(amount);
    return 'Rs. $formatted';
  }
}

class DateFormatter {
  DateFormatter._();

  static final DateFormat _orderTimestampFormat =
      DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _shortDateFormat = DateFormat('dd MMM yyyy');

  /// Formats an order timestamp as `06 Dec 2026, 01:30 PM`.
  static String formatOrderTimestamp(DateTime dateTime) {
    return _orderTimestampFormat.format(dateTime);
  }

  /// Formats a date as `06 Dec 2026`.
  static String formatShortDate(DateTime dateTime) {
    return _shortDateFormat.format(dateTime);
  }

  /// Formats a relative timestamp for notifications (e.g., `2 mins ago`, `1 hour ago`).
  static String formatRelativeTime(DateTime dateTime, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final diff = reference.difference(dateTime);

    if (diff.inSeconds < 60) {
      return 'Just now';
    }
    if (diff.inMinutes < 60) {
      final mins = diff.inMinutes;
      return '$mins ${mins == 1 ? 'min' : 'mins'} ago';
    }
    if (diff.inHours < 24) {
      final hours = diff.inHours;
      return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
    }
    if (diff.inDays < 7) {
      final days = diff.inDays;
      return '$days ${days == 1 ? 'day' : 'days'} ago';
    }
    return formatShortDate(dateTime);
  }
}
