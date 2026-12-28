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

  static String homeFor(UserRole? role) {
    return switch (role) {
      UserRole.admin => adminHome,
      UserRole.staff => staffHome,
      null => login,
    };
  }
}
