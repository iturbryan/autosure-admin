// Domain layer repository abstractions for clean architecture

abstract class AuthRepository {
  Future<Map<String, dynamic>> login({required String identifier, required String password});
  Future<Map<String, dynamic>> refreshToken(String refreshToken);
  Future<void> logout();
  Future<Map<String, dynamic>> getProfile();
}

abstract class ApplicationRepository {
  Future<Map<String, dynamic>> getApplications({int page, int size, String? status});
  Future<Map<String, dynamic>> getApplicationById(String id);
  Future<Map<String, dynamic>> makeDecision({required String applicationId, required String decision, required String reason});
  Future<Map<String, dynamic>> getFraudChecks(String applicationId);
  Future<Map<String, dynamic>> getRiskAssessment(String applicationId);
}

abstract class KycRepository {
  Future<Map<String, dynamic>> getKycStatus(String customerId);
  Future<Map<String, dynamic>> updateDocumentStatus({required String documentId, required String status, String? reason});
}

abstract class VehicleRepository {
  Future<Map<String, dynamic>> getVehicles({int page, int size});
  Future<Map<String, dynamic>> getVehicleById(String id);
  Future<Map<String, dynamic>> addVehicle(Map<String, dynamic> data);
  Future<Map<String, dynamic>> updateVehicle(String id, Map<String, dynamic> data);
  Future<void> deleteVehicle(String id);
  Future<Map<String, dynamic>> assignVehicle(Map<String, dynamic> data);
}

abstract class LoanRepository {
  Future<Map<String, dynamic>> getLoans({int page, int size, String? customerId});
  Future<Map<String, dynamic>> getLoanDetail(String loanId);
  Future<Map<String, dynamic>> getLoanPayments(String loanId);
}

abstract class NotificationRepository {
  Future<Map<String, dynamic>> getNotifications({int page, int size});
  Future<Map<String, dynamic>> sendNotification({required String userId, required String title, required String message, String channel});
  Future<Map<String, dynamic>> registerFcmToken({required String fcmToken, required String deviceType, required String deviceId});
  Future<void> unregisterFcmToken(String fcmToken);
}

abstract class CustomerRepository {
  Future<Map<String, dynamic>> getCustomers({int page, int size});
  Future<Map<String, dynamic>> getCustomerById(String customerId);
}

abstract class AuditRepository {
  Future<Map<String, dynamic>> getAuditLogs({int page, int size, String? eventType, String? actorId});
}

abstract class DashboardRepository {
  Future<Map<String, dynamic>> getDashboardStats();
  Future<Map<String, dynamic>> getRecentApplications();
}
