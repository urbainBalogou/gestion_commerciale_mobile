import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';
import 'mobile_session_controller.dart';

class LoginController extends GetxController {
  LoginController(this._sessionController);

  final MobileSessionController _sessionController;

  final formKey = GlobalKey<FormState>();
  final identifierController = TextEditingController();
  final passwordController = TextEditingController();
  final isSubmitting = false.obs;
  final obscurePassword = true.obs;

  @override
  void onClose() {
    identifierController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> submit() async {
    final form = formKey.currentState;

    if (form == null || !form.validate()) {
      return;
    }

    isSubmitting.value = true;

    try {
      final session = await _sessionController.login(
        identifier: identifierController.text.trim(),
        password: passwordController.text,
        deviceName: AppConfig.appName,
      );

      if (session.hasMultipleBoutiques) {
        Get.offAllNamed(AppRoutes.boutiqueSelector);
      } else {
        Get.offAllNamed(AppRoutes.home);
      }
    } on ApiException catch (error) {
      Get.snackbar('Connexion impossible', error.message);
    } finally {
      isSubmitting.value = false;
    }
  }
}
