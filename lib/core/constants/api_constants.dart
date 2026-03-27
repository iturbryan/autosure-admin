class ApiConstants {
  ApiConstants._();

  // Base URL - Change to your backend server
  static const String baseUrl = 'https://6603-197-237-180-56.ngrok-free.app';

  // Auth endpoints
  static const String login = '/api/auth/login';
  static const String register = '/api/auth/register';
  static const String refreshToken = '/api/auth/refresh';
  static const String logout = '/api/auth/logout';
  static const String verifyPhoneOtp = '/api/auth/verify-phone-otp';
  static const String verifyEmailOtp = '/api/auth/verify-email-otp';
  static const String resendPhoneOtp = '/api/auth/resend-otp/phone';
  static const String resendEmailOtp = '/api/auth/resend-otp/email';

  // Customer endpoints
  static const String customerMe = '/api/customers/me';
  static const String customers = '/api/customers';

  // Location endpoints
  static const String counties = '/api/locations/counties';

  // Verification endpoints
  static const String verifyKra = '/api/verification/kra';
  static const String verifyId = '/api/verification/id';

  // KYC endpoints
  static const String kycUpload = '/api/kyc/upload';
  static const String kycStatus = '/api/kyc/status';

  // HP Application endpoints (Customer)
  static const String hpApplications = '/api/hp/applications';

  // Admin application endpoints
  static const String adminApplications = '/api/admin/applications';
  static const String adminApplicationDecision = '/api/admin/applications'; // /{id}/decision

  // Fraud detection
  static const String fraudChecks = '/api/fraud/checks';

  // Risk engine
  static const String riskAssessment = '/api/risk';

  // Vehicle management
  static const String adminVehicles = '/api/admin/vehicles';
  static const String vehicleMakes = '/api/admin/vehicles/makes';
  static const String vehicleColors = '/api/admin/vehicles/colors';
  static const String vehicleConditions = '/api/admin/vehicles/conditions';
  static const String vehicleBodyTypes = '/api/admin/vehicles/body-types';
  static const String vehicleFuelTypes = '/api/admin/vehicles/fuel-types';
  static const String vehicleAssign = '/api/admin/vehicles/assign';
  static const String vehicleImport = '/api/admin/vehicles/import';
  static const String availableVehicles = '/api/admin/vehicles/available';
  static const String stockSheets = '/api/admin/stock-sheets/active';

  // User management
  static const String adminUsers = '/api/admin/users';
  static const String adminRoles = '/api/admin/roles';

  // Loan endpoints
  static const String loansMyLoans = '/api/loans/my';
  static const String loans = '/api/loans';
  static const String loanDetail = '/api/loans/detail';
  static const String adminLoans = '/api/admin/loans';
  static const String adminLoanPayments = '/api/admin/loans'; // /{id}/payments
  static const String adminDefaultLoans = '/api/admin/loans/defaults';

  // Payment endpoints
  static const String adminPayments = '/api/admin/payments';
  static const String adminPaymentSummary = '/api/admin/payments/summary';

  // Notification endpoints
  static const String notifications = '/api/notifications';
  static const String notificationDevices = '/api/notifications/devices';
  static const String adminNotifications = '/api/admin/notifications';

  // Audit endpoints
  static const String audit = '/api/audit';

  // Reports endpoints
  static const String adminReports = '/api/admin/reports';
  static const String adminReportsDashboard = '/api/admin/reports/dashboard';
  static const String adminReportsApplications = '/api/admin/reports/applications';
  static const String adminReportsLoans = '/api/admin/reports/loans';
  static const String adminReportsCollections = '/api/admin/reports/collections';

  // Call Logs endpoints
  static const String callLogs = '/api/call-logs';

  // Auctioneer endpoints
  static const String adminAuctioneers = '/api/admin/auctioneers';

  // Timeout
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;
}
