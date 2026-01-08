/// API Constants
/// Base URL and endpoint paths
library;

class ApiConstants {
  ApiConstants._();

  // Base URL - Change this to your server address
  static const String baseUrl = 'http://10.0.2.2:8000/api'; // Android emulator
  // static const String baseUrl = 'http://localhost:8000/api'; // iOS simulator

  // Auth endpoints
  static const String login = '/auth/login/';
  static const String register = '/auth/register/';
  static const String profile = '/auth/profile/';
  static const String refreshToken = '/auth/token/refresh/';

  // Products endpoints
  static const String products = '/products/';
  static const String categories = '/categories/';

  // Stock endpoints
  static const String barcodeCheck = '/barcode/check/';
  static const String stockOperation = '/stock/operation/';
  static const String stockLogs = '/stock/logs/';

  // Dashboard
  static const String dashboardStats = '/dashboard/stats/';
}
