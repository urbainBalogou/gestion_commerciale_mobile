import 'package:get/get.dart';

import '../../../../core/network/api_exception.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../data/models/sales_models.dart';
import '../../data/repositories/sales_repository.dart';
import 'sales_controller.dart';

class SaleDetailController extends GetxController {
  SaleDetailController({
    required this.saleId,
    required SalesRepository salesRepository,
  }) : _salesRepository = salesRepository;

  final int saleId;
  final SalesRepository _salesRepository;

  final sale = Rxn<SaleModel>();
  final isLoading = false.obs;
  final isSubmittingPayment = false.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchSale();
  }

  Future<void> fetchSale({bool silent = false}) async {
    if (!silent) {
      isLoading.value = true;
    }

    errorMessage.value = null;

    try {
      sale.value = await _salesRepository.fetchSaleDetails(saleId);
    } on ApiException catch (error) {
      errorMessage.value = error.message;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> registerPayment(CreatePaymentPayload payload) async {
    isSubmittingPayment.value = true;

    try {
      sale.value = await _salesRepository.addPayment(saleId, payload);

      if (Get.isRegistered<SalesController>()) {
        Get.find<SalesController>().fetchSales(silent: true);
      }

      if (Get.isRegistered<DashboardController>()) {
        Get.find<DashboardController>().fetchDashboard(silent: true);
      }

      Get.snackbar('Paiement enregistre', 'Le reglement a ete ajoute a la vente.');
      return true;
    } on ApiException catch (error) {
      Get.snackbar('Erreur', error.message);
      return false;
    } finally {
      isSubmittingPayment.value = false;
    }
  }
}
