import 'package:get/get.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/dashboard_summary_model.dart';
import '../../data/repositories/dashboard_repository.dart';

class DashboardController extends GetxController {
  DashboardController(this._dashboardRepository);

  final DashboardRepository _dashboardRepository;

  final selectedPeriod = 'month'.obs;
  final summary = Rxn<DashboardSummaryModel>();
  final isLoading = false.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchDashboard();
  }

  Future<void> fetchDashboard({bool silent = false}) async {
    if (!silent) {
      isLoading.value = true;
    }

    errorMessage.value = null;

    try {
      summary.value = await _dashboardRepository.fetchDashboard(
        period: selectedPeriod.value,
      );
    } on ApiException catch (error) {
      errorMessage.value = error.message;
    } catch (error) {
      // Filet de securite : une erreur inattendue doit rester visible.
      errorMessage.value = 'Impossible de charger le tableau de bord : $error';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> changePeriod(String period) async {
    selectedPeriod.value = period;
    await fetchDashboard();
  }
}
