import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/sales_models.dart';
import '../../data/repositories/sales_repository.dart';

class SalesController extends GetxController {
  SalesController(this._salesRepository);

  final SalesRepository _salesRepository;

  final searchController = TextEditingController();
  final sales = <SaleModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final selectedStatus = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSales();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchSales({bool silent = false}) async {
    if (!silent) {
      isLoading.value = true;
    }

    errorMessage.value = null;

    try {
      final result = await _salesRepository.fetchSales(
        status: selectedStatus.value.isEmpty ? null : selectedStatus.value,
        search: searchController.text.trim().isEmpty ? null : searchController.text.trim(),
      );

      sales.assignAll(result);
    } on ApiException catch (error) {
      errorMessage.value = error.message;
    } catch (error) {
      // Filet de securite : une erreur inattendue doit rester visible.
      errorMessage.value = 'Impossible de charger les ventes : $error';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> changeStatus(String status) async {
    selectedStatus.value = status;
    await fetchSales();
  }

  Future<void> clearFilters() async {
    selectedStatus.value = '';
    searchController.clear();
    await fetchSales();
  }
}
