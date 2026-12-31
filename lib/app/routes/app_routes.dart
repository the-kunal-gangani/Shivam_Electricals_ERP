import 'package:shivam_electricals/core/session/user_role.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String staffRegister = '/staff/register';
  static const String adminHome = '/admin';
  static const String staffApprovals = '/admin/staff-approvals';
  static const String staffHome = '/staff';
  static const String productPicker = '/pick/product';
  static const String dealerPicker = '/pick/dealer';
  static const String newBill = '/bills/new';
  static const String billDetail = '/bills/:id';
  static String billDetailFor(String id) => '/bills/$id';
  static const String bills = '/bills';
  static const String dealers = '/dealers';
  static const String dealerDetail = '/dealers/:id';
  static const String recordPayment = '/dealers/:dealerId/pay';
  static const String payments = '/payments';
  static const String paymentDetail = '/payments/:id';

  static String dealerDetailFor(String id) => '/dealers/$id';
  static String recordPaymentFor(String dealerId) => '/dealers/$dealerId/pay';
  static String paymentDetailFor(String id) => '/payments/$id';
  static const String outstanding = '/reports/outstanding';
  static const String lowStock = '/stock/low';
  static const String returnForm = '/returns/new';
  static const String staffApproval = staffApprovals;

  static String homeFor(UserRole? role) {
    return switch (role) {
      UserRole.admin => adminHome,
      UserRole.staff => staffHome,
      null => login,
    };
  }
}
