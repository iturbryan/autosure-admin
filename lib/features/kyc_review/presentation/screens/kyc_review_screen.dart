import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:photo_view/photo_view.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../providers/kyc_review_provider.dart';
import '../../data/models/kyc_document_model.dart';

class KycReviewScreen extends ConsumerWidget {
  final String customerId;

  const KycReviewScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(kycReviewProvider(customerId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('KYC Document Review'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref
                .read(kycReviewProvider(customerId).notifier)
                .loadKycStatus(customerId),
          ),
        ],
      ),
      body: state.isLoading
          ? const LoadingWidget(message: 'Loading KYC documents...')
          : state.errorMessage != null
              ? ErrorRetryWidget(
                  message: state.errorMessage!,
                  onRetry: () => ref
                      .read(kycReviewProvider(customerId).notifier)
                      .loadKycStatus(customerId),
                )
              : state.kycStatus == null
                  ? const EmptyStateWidget(
                      icon: Icons.description_outlined,
                      title: 'No KYC data found',
                      subtitle: 'Customer has not uploaded any documents yet',
                    )
                  : _buildContent(context, ref, state),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, KycReviewState state) {
    final kycStatus = state.kycStatus!;
    final documents = kycStatus.documents ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overall Status
          _OverallStatusCard(kycStatus: kycStatus),
          const SizedBox(height: 16),

          // Verification Checks
          _VerificationChecksCard(kycStatus: kycStatus),
          const SizedBox(height: 16),

          // Documents
          const Text(
            'Uploaded Documents',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),

          if (documents.isEmpty)
            const EmptyStateWidget(
              icon: Icons.cloud_upload_outlined,
              title: 'No documents uploaded',
            )
          else
            ...documents.map((doc) => _DocumentCard(
                  document: doc,
                  customerId: customerId,
                  ref: ref,
                )),
        ],
      ),
    );
  }
}

class _OverallStatusCard extends StatelessWidget {
  final KycStatusModel kycStatus;

  const _OverallStatusCard({required this.kycStatus});

  @override
  Widget build(BuildContext context) {
    final status = kycStatus.overallStatus ?? 'PENDING';
    final color = AppHelpers.statusColor(status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              AppHelpers.statusIcon(status),
              color: color,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'KYC Status',
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  status.replaceAll('_', ' '),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationChecksCard extends StatelessWidget {
  final KycStatusModel kycStatus;

  const _VerificationChecksCard({required this.kycStatus});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Verification Checks',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _VerificationRow(
            label: 'ID Verification',
            isVerified: kycStatus.idVerified ?? false,
          ),
          _VerificationRow(
            label: 'KRA PIN Verification',
            isVerified: kycStatus.kraVerified ?? false,
          ),
        ],
      ),
    );
  }
}

class _VerificationRow extends StatelessWidget {
  final String label;
  final bool isVerified;

  const _VerificationRow({required this.label, required this.isVerified});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            isVerified ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isVerified ? AppTheme.successColor : AppTheme.textHint,
            size: 20,
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isVerified ? AppTheme.textPrimary : AppTheme.textSecondary,
              fontWeight: isVerified ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
          const Spacer(),
          StatusBadge(status: isVerified ? 'VERIFIED' : 'PENDING'),
        ],
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  final KycDocumentModel document;
  final String customerId;
  final WidgetRef ref;

  const _DocumentCard({
    required this.document,
    required this.customerId,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Document Header
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getDocIcon(document.documentType),
                    color: AppTheme.primaryColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.displayType,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      if (document.createdAt != null)
                        Text(
                          'Uploaded ${Formatters.timeSince(DateTime.parse(document.createdAt!))}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                StatusBadge(status: document.status ?? 'PENDING'),
              ],
            ),
          ),

          // Document Image Preview
          if (document.fileUrl != null)
            GestureDetector(
              onTap: () => _showFullImage(context, document),
              child: Container(
                height: 180,
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppTheme.surfaceColor,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CachedNetworkImage(
                    imageUrl: document.fileUrl!,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    errorWidget: (_, __, ___) => const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.image_not_supported, size: 40, color: AppTheme.textHint),
                          SizedBox(height: 8),
                          Text('Preview unavailable', style: TextStyle(color: AppTheme.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            Container(
              height: 120,
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: AppTheme.surfaceColor,
              ),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.image_outlined, size: 40, color: AppTheme.textHint),
                    SizedBox(height: 8),
                    Text('No image available', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
            ),

          // Rejection reason
          if (document.rejectionReason != null && document.rejectionReason!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.errorColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 16, color: AppTheme.errorColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        document.rejectionReason!,
                        style: const TextStyle(fontSize: 12, color: AppTheme.errorColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Action Buttons
          if (document.status != 'VERIFIED')
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showRejectDialog(context),
                      icon: const Icon(Icons.close, size: 16),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.errorColor,
                        side: const BorderSide(color: AppTheme.errorColor),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _requestResubmission(context),
                      icon: const Icon(Icons.replay, size: 16),
                      label: const Text('Resubmit'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.warningColor,
                        side: const BorderSide(color: AppTheme.warningColor),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _verifyDocument(context),
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Verify'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.successColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            const SizedBox(height: 14),
        ],
      ),
    );
  }

  IconData _getDocIcon(String? type) {
    switch (type) {
      case 'ID_FRONT':
      case 'ID_BACK':
        return Icons.badge_outlined;
      case 'KRA_CERTIFICATE':
        return Icons.description_outlined;
      case 'PASSPORT_PHOTO':
        return Icons.photo_camera_outlined;
      default:
        return Icons.insert_drive_file_outlined;
    }
  }

  void _showFullImage(BuildContext context, KycDocumentModel doc) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text(doc.displayType),
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          backgroundColor: Colors.black,
          body: doc.fileUrl != null
              ? PhotoView(
                  imageProvider: CachedNetworkImageProvider(doc.fileUrl!),
                  minScale: PhotoViewComputedScale.contained,
                  maxScale: PhotoViewComputedScale.covered * 3,
                )
              : const Center(
                  child: Text(
                    'Image not available',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
        ),
      ),
    );
  }

  Future<void> _verifyDocument(BuildContext context) async {
    if (document.id == null) return;
    final success = await ref
        .read(kycReviewProvider(customerId).notifier)
        .updateDocumentStatus(documentId: document.id!, status: 'VERIFIED');
    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Document verified'),
          backgroundColor: AppTheme.successColor,
        ),
      );
      ref.read(kycReviewProvider(customerId).notifier).loadKycStatus(customerId);
    }
  }

  void _showRejectDialog(BuildContext context) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Document'),
        content: TextField(
          controller: reasonController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Enter rejection reason...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (reasonController.text.isEmpty) return;
              Navigator.pop(ctx);
              if (document.id != null) {
                final success = await ref
                    .read(kycReviewProvider(customerId).notifier)
                    .updateDocumentStatus(
                      documentId: document.id!,
                      status: 'REJECTED',
                      reason: reasonController.text,
                    );
                if (success && context.mounted) {
                  ref.read(kycReviewProvider(customerId).notifier).loadKycStatus(customerId);
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  Future<void> _requestResubmission(BuildContext context) async {
    if (document.id == null) return;
    final success = await ref
        .read(kycReviewProvider(customerId).notifier)
        .updateDocumentStatus(
          documentId: document.id!,
          status: 'RESUBMISSION_REQUIRED',
          reason: 'Please resubmit a clearer copy',
        );
    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Resubmission requested'),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      ref.read(kycReviewProvider(customerId).notifier).loadKycStatus(customerId);
    }
  }
}

