import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../auth/presentation/controllers/mobile_session_controller.dart';
import '../../../catalog/presentation/controllers/catalog_controller.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../../sales/presentation/controllers/sales_controller.dart';

class HomeController extends GetxController {
  HomeController(this._sessionController);

  final MobileSessionController _sessionController;
  final currentIndex = 0.obs;

  void changeIndex(int index) {
    currentIndex.value = index;
    _refreshTab(index);
  }

  /// Les trois onglets vivent dans un IndexedStack : ils ne sont construits
  /// qu'une fois, à l'ouverture de la session. Sans ce rafraîchissement, un
  /// produit ajouté depuis le web (ou une vente encaissée par un collègue)
  /// resterait invisible jusqu'au redémarrage de l'application.
  void _refreshTab(int index) {
    switch (index) {
      case 0:
        if (Get.isRegistered<DashboardController>()) {
          Get.find<DashboardController>().fetchDashboard(silent: true);
        }
        break;
      case 1:
        if (Get.isRegistered<SalesController>()) {
          Get.find<SalesController>().fetchSales(silent: true);
        }
        break;
      case 2:
        if (Get.isRegistered<CatalogController>()) {
          Get.find<CatalogController>().fetchCatalog(silent: true);
        }
        break;
    }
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
