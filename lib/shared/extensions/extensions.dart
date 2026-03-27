import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

/// String extensions
extension StringX on String {
  String get capitalize =>
      isEmpty ? '' : '${this[0].toUpperCase()}${substring(1).toLowerCase()}';

  String get titleCase => split(' ').map((w) => w.capitalize).join(' ');

  String get initials {
    final parts = trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return length >= 2 ? substring(0, 2).toUpperCase() : toUpperCase();
  }

  String get maskPhone {
    if (length < 6) return this;
    return '${substring(0, 4)}****${substring(length - 3)}';
  }

  String get maskEmail {
    final parts = split('@');
    if (parts.length != 2) return this;
    final name = parts[0];
    final domain = parts[1];
    if (name.length <= 2) return this;
    return '${name[0]}${'*' * (name.length - 2)}${name[name.length - 1]}@$domain';
  }

  String get humanize => replaceAll('_', ' ').replaceAll('-', ' ').titleCase;

  bool get isValidEmail =>
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);

  bool get isValidPhone =>
      RegExp(r'^\+?[0-9]{10,15}$').hasMatch(replaceAll(' ', ''));

  bool get isValidKenyanId =>
      RegExp(r'^[0-9]{7,8}$').hasMatch(this);

  bool get isValidKraPin =>
      RegExp(r'^[A-Z][0-9]{9}[A-Z]$').hasMatch(toUpperCase());
}

/// Nullable String extensions
extension NullableStringX on String? {
  String get orEmpty => this ?? '';
  String get orNA => this ?? 'N/A';
  bool get isNullOrEmpty => this == null || this!.isEmpty;
  bool get isNotNullOrEmpty => this != null && this!.isNotEmpty;
}

/// DateTime extensions
extension DateTimeX on DateTime {
  String get formatted => Formatters.date(this);
  String get formattedDateTime => Formatters.dateTime(this);
  String get shortFormatted => Formatters.shortDate(this);
  String get timeFormatted => Formatters.time(this);
  String get timeAgo => Formatters.timeSince(this);

  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }

  bool get isPast => isBefore(DateTime.now());
  bool get isFuture => isAfter(DateTime.now());

  int get daysFromNow => DateTime.now().difference(this).inDays.abs();
}

/// Double extensions
extension DoubleX on double {
  String get currency => Formatters.currency(this);
  String get compactCurrency => Formatters.compactCurrency(this);
  String get percentage => Formatters.percentage(this);

  Color get riskColor {
    if (this >= 80) return AppTheme.riskLow;
    if (this >= 60) return AppTheme.riskMedium;
    return AppTheme.riskHigh;
  }

  String get riskLabel {
    if (this >= 80) return 'Low Risk';
    if (this >= 60) return 'Medium Risk';
    return 'High Risk';
  }
}

/// Num extensions
extension NumX on num {
  String get formatted => Formatters.number(this);
}

/// BuildContext extensions
extension BuildContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get screenSize => mediaQuery.size;
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;
  bool get isTablet => screenWidth >= 600;
  bool get isDesktop => screenWidth >= 1024;
  EdgeInsets get padding => mediaQuery.padding;

  void showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.successColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void showErrorSnackBar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void showInfoSnackBar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.infoColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// List extensions
extension ListX<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
  T? get lastOrNull => isEmpty ? null : last;
}
