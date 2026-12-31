class ApiEndpoints {
  static const String login = '/auth/login';
  static const String registerStaff = '/auth/register';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';
  static const String stores = '/stores';
  static const String staff = '/users/staff';
  static String rejectStaff(String staffId) => '$staff/$staffId/reject';
  static const String products = '/products';
  static const String dealers = '/dealers';
  static const String dealerTypes = '/dealers/types';
  static const String bills = '/bills';
  static const String payments = '/payments';
  static const String billShop = '/bills/shop';
  static const String returns = '/returns';
  static const String stockLow = '/stock/low';
  static const String reportSummary = '/reports/summary';
  static const String reportDaily = '/reports/daily-sales';
  static const String reportTopDealers = '/reports/top-dealers';
  static const String reportStaffSales = '/reports/staff-sales';
  static const String reportOutstanding = '/reports/outstanding';
  static const String reportMySummary = '/reports/my-summary';
}
