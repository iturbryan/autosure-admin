import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppHelpers {
  AppHelpers._();

  static void showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppTheme.errorColor : AppTheme.successColor,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static Future<bool?> showConfirmDialog(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    Color? confirmColor,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(cancelText),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: confirmColor != null
                ? ElevatedButton.styleFrom(backgroundColor: confirmColor)
                : null,
            child: Text(confirmText),
          ),
        ],
      ),
    );
  }

  static Color statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'APPROVED':
      case 'VERIFIED':
      case 'PAID':
      case 'ACTIVE':
        return AppTheme.successColor;
      case 'PENDING_REVIEW':
      case 'SUBMITTED':
      case 'PENDING':
      case 'PROCESSING':
        return AppTheme.warningColor;
      case 'REJECTED':
      case 'FAILED':
      case 'DEFAULTED':
      case 'OVERDUE':
        return AppTheme.errorColor;
      case 'INACTIVE':
      case 'DISABLED':
      case 'DEACTIVATED':
        return AppTheme.textSecondary;
      default:
        return AppTheme.textSecondary;
    }
  }

  static IconData statusIcon(String status) {
    switch (status.toUpperCase()) {
      case 'APPROVED':
      case 'VERIFIED':
        return Icons.check_circle;
      case 'PENDING_REVIEW':
      case 'SUBMITTED':
      case 'PENDING':
        return Icons.schedule;
      case 'REJECTED':
      case 'FAILED':
        return Icons.cancel;
      case 'ADDITIONAL_DOCS_REQUIRED':
        return Icons.description;
      default:
        return Icons.info;
    }
  }

  static Color riskColor(double score) {
    if (score >= 80) return AppTheme.riskLow;
    if (score >= 60) return AppTheme.riskMedium;
    return AppTheme.riskHigh;
  }
}
