import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final _currencyFormat = NumberFormat.currency(
    symbol: 'KES ',
    decimalDigits: 2,
    locale: 'en_KE',
  );

  static final _compactCurrency = NumberFormat.compactCurrency(
    symbol: 'KES ',
    decimalDigits: 0,
    locale: 'en_KE',
  );

  static final _dateFormat = DateFormat('dd MMM yyyy');
  static final _dateTimeFormat = DateFormat('dd MMM yyyy, HH:mm');
  static final _shortDateFormat = DateFormat('dd/MM/yyyy');
  static final _timeFormat = DateFormat('HH:mm');
  static final _numberFormat = NumberFormat('#,##0', 'en_KE');

  static String currency(double amount) => _currencyFormat.format(amount);
  static String compactCurrency(double amount) => _compactCurrency.format(amount);
  static String date(DateTime date) => _dateFormat.format(date);
  static String dateTime(DateTime date) => _dateTimeFormat.format(date);
  static String shortDate(DateTime date) => _shortDateFormat.format(date);
  static String time(DateTime date) => _timeFormat.format(date);
  static String number(num value) => _numberFormat.format(value);

  static String percentage(double value) => '${value.toStringAsFixed(1)}%';

  static String riskLevel(double score) {
    if (score >= 80) return 'Low Risk';
    if (score >= 60) return 'Medium Risk';
    return 'High Risk';
  }

  static String phoneNumber(String phone) {
    if (phone.startsWith('+254')) {
      return '+254 ${phone.substring(4, 7)} ${phone.substring(7)}';
    }
    return phone;
  }

  static String truncate(String text, {int maxLength = 30}) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  static String initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return parts.first.substring(0, 2).toUpperCase();
  }

  static String timeSince(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()}y ago';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()}mo ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}

