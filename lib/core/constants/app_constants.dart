class AppConstants {
  AppConstants._();

  static const String appName = 'AutoSure Admin';
  static const String appTagline = 'HP Vehicle Financing Platform';
  static const String appVersion = '1.0.0';

  // Storage keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userRoleKey = 'user_role';
  static const String userIdKey = 'user_id';
  static const String userEmailKey = 'user_email';
  static const String userNameKey = 'user_name';
  static const String biometricEnabledKey = 'biometric_enabled';
  static const String onboardingCompleteKey = 'onboarding_complete';
  static const String fcmTokenKey = 'fcm_token';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Risk score thresholds
  static const double highRiskThreshold = 60.0;
  static const double mediumRiskThreshold = 80.0;

  // Application statuses
  static const String statusSubmitted = 'SUBMITTED';
  static const String statusPendingReview = 'PENDING_REVIEW';
  static const String statusApproved = 'APPROVED';
  static const String statusRejected = 'REJECTED';
  static const String statusAdditionalDocs = 'ADDITIONAL_DOCS_REQUIRED';

  // Decision types
  static const String decisionApprove = 'APPROVE';
  static const String decisionReject = 'REJECT';
  static const String decisionRequestDocs = 'REQUEST_DOCS';

  // KYC Document types
  static const String docIdFront = 'ID_FRONT';
  static const String docIdBack = 'ID_BACK';
  static const String docKraCert = 'KRA_CERTIFICATE';
  static const String docPassportPhoto = 'PASSPORT_PHOTO';

  // Vehicle conditions
  static const String conditionNew = 'NEW';
  static const String conditionForeignUsed = 'FOREIGN_USED';
  static const String conditionLocalUsed = 'LOCAL_USED';

  // User roles
  static const String roleAdmin = 'ADMIN';
  static const String roleDealerAgent = 'DEALER_AGENT';
  static const String roleRiskOfficer = 'RISK_OFFICER';
  static const String roleCustomer = 'CUSTOMER';
}

