import 'package:get/get.dart';
import 'package:shivam_electricals/app/middleware/auth_middleware.dart';
import 'package:shivam_electricals/app/middleware/role_middleware.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/session/user_role.dart';
import 'package:shivam_electricals/features/auth/bindings/auth_binding.dart';
import 'package:shivam_electricals/features/auth/bindings/staff_registration_binding.dart';
import 'package:shivam_electricals/features/auth/views/login_view.dart';
import 'package:shivam_electricals/features/auth/views/staff_registration_view.dart';
import 'package:shivam_electricals/features/billing/bindings/bill_detail_binding.dart';
import 'package:shivam_electricals/features/billing/bindings/bill_list_binding.dart';
import 'package:shivam_electricals/features/billing/bindings/billing_binding.dart';
import 'package:shivam_electricals/features/billing/views/bill_detail_view.dart';
import 'package:shivam_electricals/features/billing/views/bill_list_view.dart';
import 'package:shivam_electricals/features/billing/views/billing_view.dart';
import 'package:shivam_electricals/features/dashboard/bindings/dashboard_binding.dart';
import 'package:shivam_electricals/features/dashboard/views/admin_home_view.dart';
import 'package:shivam_electricals/features/dashboard/views/staff_home_view.dart';
import 'package:shivam_electricals/features/dealers/bindings/dealer_picker_binding.dart';
import 'package:shivam_electricals/features/dealers/views/dealer_picker_view.dart';
import 'package:shivam_electricals/features/products/bindings/product_picker_binding.dart';
import 'package:shivam_electricals/features/products/views/product_picker_view.dart';
import 'package:shivam_electricals/features/splash/bindings/splash_binding.dart';
import 'package:shivam_electricals/features/splash/views/splash_view.dart';
import 'package:shivam_electricals/features/staff/bindings/staff_approval_binding.dart';
import 'package:shivam_electricals/features/staff/views/staff_approval_view.dart';
import 'package:shivam_electricals/features/dealers/bindings/dealer_detail_binding.dart';
import 'package:shivam_electricals/features/dealers/views/dealer_detail_view.dart';
import 'package:shivam_electricals/features/dealers/views/dealer_list_view.dart';
import 'package:shivam_electricals/features/payments/bindings/payment_detail_binding.dart';
import 'package:shivam_electricals/features/payments/bindings/payment_list_binding.dart';
import 'package:shivam_electricals/features/payments/bindings/record_payment_binding.dart';
import 'package:shivam_electricals/features/payments/views/payment_detail_view.dart';
import 'package:shivam_electricals/features/payments/views/payment_list_view.dart';
import 'package:shivam_electricals/features/payments/views/record_payment_view.dart';
import 'package:shivam_electricals/features/reports/bindings/report_binding.dart';
import 'package:shivam_electricals/features/reports/views/low_stock_view.dart';
import 'package:shivam_electricals/features/reports/views/outstanding_view.dart';
import 'package:shivam_electricals/features/returns/bindings/return_form_binding.dart';
import 'package:shivam_electricals/features/returns/views/return_form_view.dart';

class AppPages {
  static final List<GetPage<dynamic>> pages = [
    GetPage<dynamic>(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.staffRegister,
      page: () => const StaffRegistrationView(),
      binding: StaffRegistrationBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.adminHome,
      page: () => const AdminHomeView(),
      binding: OwnerDashboardBinding(),
      middlewares: [AuthMiddleware(), RoleMiddleware(UserRole.admin)],
    ),
    GetPage<dynamic>(
      name: AppRoutes.staffApprovals,
      page: () => const StaffApprovalView(),
      binding: StaffApprovalBinding(),
      middlewares: [AuthMiddleware(), RoleMiddleware(UserRole.admin)],
    ),
    GetPage<dynamic>(
      name: AppRoutes.staffHome,
      page: () => const StaffHomeView(),
      binding: StaffDashboardBinding(),
      middlewares: [AuthMiddleware(), RoleMiddleware(UserRole.staff)],
    ),
    GetPage<dynamic>(
      name: AppRoutes.productPicker,
      page: () => const ProductPickerView(),
      binding: ProductPickerBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.dealerPicker,
      page: () => const DealerPickerView(),
      binding: DealerPickerBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.newBill,
      page: () => const BillingView(),
      binding: BillingBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.billDetail,
      page: () => const BillDetailView(),
      binding: BillDetailBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.bills,
      page: () => const BillListView(),
      binding: BillListBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.dealers,
      page: () => const DealerListView(),
      binding: DealerPickerBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.recordPayment,
      page: () => const RecordPaymentView(),
      binding: RecordPaymentBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.dealerDetail,
      page: () => const DealerDetailView(),
      binding: DealerDetailBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.payments,
      page: () => const PaymentListView(),
      binding: PaymentListBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.paymentDetail,
      page: () => const PaymentDetailView(),
      binding: PaymentDetailBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.outstanding,
      page: () => const OutstandingView(),
      binding: OutstandingBinding(),
      middlewares: [AuthMiddleware(), RoleMiddleware(UserRole.admin)],
    ),
    GetPage<dynamic>(
      name: AppRoutes.lowStock,
      page: () => const LowStockView(),
      binding: LowStockBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<dynamic>(
      name: AppRoutes.returnForm,
      page: () => const ReturnFormView(),
      binding: ReturnFormBinding(),
      middlewares: [AuthMiddleware(), RoleMiddleware(UserRole.admin)],
    ),
  ];
}
