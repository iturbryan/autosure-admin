class AppException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  AppException({required this.message, this.statusCode, this.data});

  @override
  String toString() => 'AppException($statusCode): $message';
}

class NetworkException extends AppException {
  NetworkException({super.message = 'Network connection error. Please check your internet.'});
}

class UnauthorizedException extends AppException {
  UnauthorizedException({super.message = 'Session expired. Please login again.', super.statusCode = 401});
}

class ForbiddenException extends AppException {
  ForbiddenException({super.message = 'You do not have permission to perform this action.', super.statusCode = 403});
}

class NotFoundException extends AppException {
  NotFoundException({super.message = 'Resource not found.', super.statusCode = 404});
}

class ServerException extends AppException {
  ServerException({super.message = 'Server error. Please try again later.', super.statusCode = 500});
}

class ValidationException extends AppException {
  final Map<String, dynamic>? errors;
  ValidationException({super.message = 'Validation error.', this.errors, super.statusCode = 422});
}

class TimeoutException extends AppException {
  TimeoutException({super.message = 'Request timeout. Please try again.'});
}

