import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/models/auth_models.dart';
import 'mobile_session_controller.dart';

class BoutiqueSelectorController extends GetxController {
  BoutiqueSelectorController(this._sessionController);

  final MobileSessionController _sessionController;

  final isSubmitting = false.obs;

  List<BoutiqueAccessModel> get boutiques => _sessionController.boutiques;
  BoutiqueAccessModel? get currentBoutique => _sessionController.currentBoutique;

  Future<void> selectBoutique(BoutiqueAccessModel boutique) async {
    if (currentBoutique?.id == boutique.id) {
      Get.offAllNamed(AppRoutes.home);
      return;
    }

    isSubmitting.value = true;

    try {
      await _sessionController.selectBoutique(boutique.id);
      Get.offAllNamed(AppRoutes.home);
    } on ApiException catch (error) {
      Get.snackbar('Boutique indisponible', error.message);
    } finally {
      isSubmitting.value = false;
    }
  }
}
