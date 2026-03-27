import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/helpers.dart';
import '../providers/call_logs_provider.dart';

/// Initiates a phone call directly to a customer and shows a post-call form to log details.
/// Checks for CALL_PHONE permission first and requests it if not granted.
Future<void> initiateCustomerCall({
  required BuildContext context,
  required WidgetRef ref,
  required String loanId,
  required String customerId,
  required String customerName,
  required String phoneNumber,
}) async {
  // ── 1. Check & request phone permission ──
  PermissionStatus status = await Permission.phone.status;

  if (!status.isGranted) {
    status = await Permission.phone.request();

    if (!status.isGranted) {
      if (!context.mounted) return;

      if (status.isPermanentlyDenied) {
        // Permission permanently denied – prompt user to open app settings
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Phone Permission Required'),
            content: const Text(
              'Phone call permission has been permanently denied. '
              'Please open app settings and grant the Phone permission to place calls directly.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  openAppSettings();
                  Navigator.pop(ctx);
                },
                child: const Text('Open Settings'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Phone permission is required to place calls directly.'),
          ),
        );
      }
      return;
    }
  }

  // ── 2. Permission granted → place direct call ──
  final callStartTime = DateTime.now();
  bool launched = false;

  try {
    final result = await FlutterPhoneDirectCaller.callNumber(phoneNumber);
    launched = result ?? false;
  } catch (_) {
    // Direct caller not available (e.g. emulator, desktop)
  }

  // Calculate elapsed duration (time between call start and returning to the app)
  final callEndTime = DateTime.now();
  final elapsedSeconds = callEndTime.difference(callStartTime).inSeconds;
  final elapsedMinutes = elapsedSeconds ~/ 60;
  final remainingSeconds = elapsedSeconds % 60;

  if (!launched && context.mounted) {
    // Fallback: copy number to clipboard
    await Clipboard.setData(ClipboardData(text: phoneNumber));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Number $phoneNumber copied. Call manually, then log the call below.',
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  // ── 3. Show post-call log form with pre-filled duration ──
  if (context.mounted) {
    await Future.delayed(Duration(milliseconds: launched ? 500 : 100));
    if (context.mounted) {
      showPostCallForm(
        context: context,
        ref: ref,
        loanId: loanId,
        customerId: customerId,
        customerName: customerName,
        phoneNumber: phoneNumber,
        callStartTime: callStartTime,
        elapsedMinutes: launched ? elapsedMinutes : 0,
        elapsedSeconds: launched ? remainingSeconds : 0,
      );
    }
  }
}

void showPostCallForm({
  required BuildContext context,
  required WidgetRef ref,
  required String loanId,
  required String customerId,
  required String customerName,
  required String phoneNumber,
  required DateTime callStartTime,
  int elapsedMinutes = 0,
  int elapsedSeconds = 0,
}) {
  final formKey = GlobalKey<FormState>();
  final feedbackController = TextEditingController();
  final durationMinController = TextEditingController(text: '$elapsedMinutes');
  final durationSecController = TextEditingController(text: '$elapsedSeconds');
  bool isSubmitting = false;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return PopScope(
            canPop: false,
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.successColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.call_end,
                                color: AppTheme.successColor, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Log Call Details',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$customerName • $phoneNumber',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Duration
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: durationMinController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Minutes',
                                prefixIcon:
                                    const Icon(Icons.timer_outlined),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return null;
                                if (int.tryParse(v) == null) {
                                  return 'Invalid';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: durationSecController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Seconds',
                                prefixIcon:
                                    const Icon(Icons.timer_outlined),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return null;
                                final sec = int.tryParse(v);
                                if (sec == null) return 'Invalid';
                                if (sec > 59) return 'Max 59';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Feedback
                      TextFormField(
                        controller: feedbackController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Feedback *',
                          hintText:
                              'Summary of what was discussed...',
                          alignLabelWithHint: true,
                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(bottom: 48),
                            child: Icon(Icons.notes),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Please enter feedback';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Actions
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: isSubmitting
                                  ? null
                                  : () => Navigator.pop(ctx),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Skip'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: isSubmitting
                                  ? null
                                  : () async {
                                      if (!(formKey.currentState?.validate() ??
                                          false)) return;

                                      setModalState(
                                          () => isSubmitting = true);

                                      final mins = int.tryParse(
                                              durationMinController.text) ??
                                          0;
                                      final secs = int.tryParse(
                                              durationSecController.text) ??
                                          0;
                                      final totalSeconds =
                                          (mins * 60) + secs;

                                      // Split callStartTime into date and time for API
                                      final dateStr =
                                          '${callStartTime.year}-${callStartTime.month.toString().padLeft(2, '0')}-${callStartTime.day.toString().padLeft(2, '0')}';
                                      final timeStr =
                                          '${callStartTime.hour.toString().padLeft(2, '0')}:${callStartTime.minute.toString().padLeft(2, '0')}:${callStartTime.second.toString().padLeft(2, '0')}.${callStartTime.millisecond.toString().padLeft(3, '0')}';

                                      final data = {
                                        'loan_id': loanId,
                                        'customer_id': customerId,
                                        'call_date': dateStr,
                                        'call_time': timeStr,
                                        'duration_seconds': totalSeconds,
                                        'feedback':
                                            feedbackController.text.trim(),
                                      };

                                      final success = await ref
                                          .read(callLogsProvider.notifier)
                                          .submitCallLog(data);

                                      setModalState(
                                          () => isSubmitting = false);

                                      if (ctx.mounted) {
                                        Navigator.pop(ctx);
                                      }
                                      if (context.mounted) {
                                        if (success) {
                                          AppHelpers.showSnackBar(context,
                                              'Call log saved successfully');
                                        } else {
                                          AppHelpers.showSnackBar(
                                              context,
                                              'Failed to save call log',
                                              isError: true);
                                        }
                                      }
                                    },
                              icon: isSubmitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.save, size: 18),
                              label: Text(
                                  isSubmitting ? 'Saving...' : 'Save Log'),
                              style: ElevatedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

