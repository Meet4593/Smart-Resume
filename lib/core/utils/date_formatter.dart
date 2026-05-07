import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final DateFormat _displayFormat = DateFormat('MMM dd, yyyy');
  static final DateFormat _shortFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _isoFormat = DateFormat("yyyy-MM-dd'T'HH:mm:ss");
  static final DateFormat _monthYear = DateFormat('MMMM yyyy');
  static final DateFormat _dayMonth = DateFormat('dd MMM');

  static String toDisplay(DateTime date) => _displayFormat.format(date);

  static String toShort(DateTime date) => _shortFormat.format(date);

  static String toIso(DateTime date) => _isoFormat.format(date);

  static String toMonthYear(DateTime date) => _monthYear.format(date);

  static String toDayMonth(DateTime date) => _dayMonth.format(date);

  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()}mo ago';
    return '${(diff.inDays / 365).floor()}y ago';
  }

  static DateTime? parse(String? value) {
    if (value == null || value.isEmpty) return null;
    try {
      return DateTime.parse(value);
    } catch (_) {
      return null;
    }
  }

  static String formatForPicker(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }
}
