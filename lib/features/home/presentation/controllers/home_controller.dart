import 'package:get/get.dart';

class HomeController extends GetxController {
  final currentIndex = 0.obs;

  void changeIndex(int index) {
    currentIndex.value = index;
  }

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
}
