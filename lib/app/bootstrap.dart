import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/network/api_client.dart';
import 'package:shivam_electricals/core/session/auth_user.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/core/storage/secure_storage_service.dart';
import 'package:shivam_electricals/features/auth/data/auth_repository.dart';
import 'package:shivam_electricals/features/billing/data/bill_repository.dart';
import 'package:shivam_electricals/features/dealers/data/dealer_repository.dart';
import 'package:shivam_electricals/features/payments/data/payment_repository.dart';
import 'package:shivam_electricals/features/products/data/product_repository.dart';
import 'package:shivam_electricals/features/reports/data/report_repository.dart';
import 'package:shivam_electricals/features/returns/data/return_repository.dart';

class Bootstrap {
  static Future<void> init() async {
    final storage = Get.put(SecureStorageService(), permanent: true);
    final session = Get.put(SessionService(storage), permanent: true);
    await session.restore();

    final api = Get.put(ApiClient(session), permanent: true);
    Get.put(AuthRepository(api), permanent: true);
    Get.put(ProductRepository(api), permanent: true);
    Get.put(DealerRepository(api), permanent: true);
    Get.put(BillRepository(api), permanent: true);
    Get.put(PaymentRepository(api), permanent: true);
    Get.put(ReportRepository(api), permanent: true);
    Get.put(ReturnRepository(api), permanent: true);

    // Keep route handling centralized when a session expires or is cleared.
    ever<AuthUser?>(session.user, (user) {
      if (user == null) Get.offAllNamed(AppRoutes.login);
    });
  }
}
