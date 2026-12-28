import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/network/api_client.dart';
import 'package:shivam_electricals/core/session/session_service.dart';
import 'package:shivam_electricals/core/storage/secure_storage_service.dart';
import 'package:shivam_electricals/features/auth/data/auth_repository.dart';
import 'package:shivam_electricals/features/splash/bindings/splash_binding.dart';
import 'package:shivam_electricals/features/splash/views/splash_view.dart';
import 'package:shivam_electricals/core/session/user_role.dart';

void main() {
  tearDown(() {
    Get.reset();
  });

  test('unknown roles use least-privilege staff access', () {
    expect(UserRole.parse('unknown'), UserRole.staff);
    expect(UserRole.parse('admin'), UserRole.admin);
  });

  testWidgets('splash automatically routes to login', (tester) async {
    final session = SessionService(SecureStorageService());
    Get.put<SessionService>(session);
    Get.put<AuthRepository>(AuthRepository(ApiClient(session)));

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoutes.splash,
        getPages: [
          GetPage<dynamic>(
            name: AppRoutes.splash,
            page: () => const SplashView(),
            binding: SplashBinding(),
          ),
          GetPage<dynamic>(
            name: AppRoutes.login,
            page: () => const Text('Login destination'),
          ),
        ],
      ),
    );
    await tester.pump(const Duration(milliseconds: 301));
    await tester.pumpAndSettle();

    expect(find.text('Login destination'), findsOneWidget);
  });
}
