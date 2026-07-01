import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import 'mobile_session_controller.dart';

class SplashController extends GetxController {
  SplashController(this._sessionController);

  final MobileSessionController _sessionController;

  @override
  Future<void> onReady() async {
    super.onReady();

    await _sessionController.bootstrap();

    if (_sessionController.isAuthenticated) {
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }
}
