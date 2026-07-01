import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../auth/presentation/controllers/mobile_session_controller.dart';

class HomeController extends GetxController {
  HomeController(this._sessionController);

  final MobileSessionController _sessionController;
  final currentIndex = 0.obs;

  void changeIndex(int index) {
    currentIndex.value = index;
  }

  String get currentBoutiqueName => _sessionController.currentBoutique?.nom ?? 'Boutique';
  String get currentUserName => _sessionController.currentUser?.name ?? 'Utilisateur';

  String get title {
    return switch (currentIndex.value) {
      0 => 'Pilotage',
      1 => 'Ventes',
      _ => 'Catalogue',
    };
  }

  String get subtitle {
    return switch (currentIndex.value) {
      0 => 'Vue commerciale et indicateurs temps reel',
      1 => 'Suivi des factures, encaissements et details',
      _ => 'Produits vendables et clients disponibles',
    };
  }

  void openBoutiqueSelector() {
    Get.toNamed(AppRoutes.boutiqueSelector);
  }

  Future<void> logout() async {
    await _sessionController.logout();
    Get.offAllNamed(AppRoutes.login);
  }
}
