import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/kyc_service.dart';
import '../../data/models/kyc_document_model.dart';

class KycReviewState {
  final bool isLoading;
  final KycStatusModel? kycStatus;
  final String? errorMessage;

  const KycReviewState({this.isLoading = false, this.kycStatus, this.errorMessage});

  KycReviewState copyWith({bool? isLoading, KycStatusModel? kycStatus, String? errorMessage}) {
    return KycReviewState(
      isLoading: isLoading ?? this.isLoading,
      kycStatus: kycStatus ?? this.kycStatus,
      errorMessage: errorMessage,
    );
  }
}

class KycReviewNotifier extends StateNotifier<KycReviewState> {
  final KycService _service;

  KycReviewNotifier(this._service) : super(const KycReviewState());

  Future<void> loadKycStatus(String customerId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _service.getKycStatus(customerId);
      KycStatusModel? status;
      if (response['data'] != null) {
        status = KycStatusModel.fromJson(response['data'] as Map<String, dynamic>);
      }
      state = state.copyWith(isLoading: false, kycStatus: status);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<bool> updateDocumentStatus({
    required String documentId,
    required String status,
    String? reason,
  }) async {
    try {
      await _service.updateDocumentStatus(
        documentId: documentId,
        status: status,
        reason: reason,
      );
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }
}

final kycReviewProvider =
    StateNotifierProvider.family<KycReviewNotifier, KycReviewState, String>((ref, customerId) {
  final notifier = KycReviewNotifier(ref.watch(kycServiceProvider));
  notifier.loadKycStatus(customerId);
  return notifier;
});

