import 'package:get/get.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/catalog_models.dart';
import '../../data/repositories/catalog_repository.dart';

class CatalogController extends GetxController {
  CatalogController(this._catalogRepository);

  final CatalogRepository _catalogRepository;

  final products = <ProductModel>[].obs;
  final clients = <ClientModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchCatalog();
  }

  Future<void> fetchCatalog({bool silent = false}) async {
    if (!silent) {
      isLoading.value = true;
    }

    errorMessage.value = null;

    try {
      final values = await Future.wait([
        _catalogRepository.fetchProducts(),
        _catalogRepository.fetchClients(),
      ]);

      products.assignAll(values[0] as List<ProductModel>);
      clients.assignAll(values[1] as List<ClientModel>);
    } on ApiException catch (error) {
      errorMessage.value = error.message;
    } catch (error) {
      // Sans ce filet, toute erreur inattendue laisserait un ecran vide
      // sans le moindre message, comme si le catalogue etait vraiment vide.
      errorMessage.value = 'Impossible de charger le catalogue : $error';
    } finally {
      isLoading.value = false;
    }
  }
}
