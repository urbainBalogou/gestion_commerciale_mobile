import 'package:get/get.dart';

import '../../core/network/api_client.dart';
import '../../core/storage/session_storage.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/presentation/controllers/mobile_session_controller.dart';
import '../../features/catalog/data/repositories/catalog_repository.dart';
import '../../features/dashboard/data/repositories/dashboard_repository.dart';
import '../../features/sales/data/repositories/sales_repository.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ApiClient(), permanent: true);
    Get.put(SessionStorage(), permanent: true);
    Get.put(AuthRepository(Get.find<ApiClient>()), permanent: true);
    Get.put(
      MobileSessionController(
        Get.find<AuthRepository>(),
        Get.find<SessionStorage>(),
        Get.find<ApiClient>(),
      ),
      permanent: true,
    );
    Get.put(CatalogRepository(Get.find<ApiClient>()), permanent: true);
    Get.put(DashboardRepository(Get.find<ApiClient>()), permanent: true);
    Get.put(SalesRepository(Get.find<ApiClient>()), permanent: true);
  }
}
