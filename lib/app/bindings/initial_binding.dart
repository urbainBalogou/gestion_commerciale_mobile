import 'package:get/get.dart';

import '../../core/network/api_client.dart';
import '../../features/catalog/data/repositories/catalog_repository.dart';
import '../../features/dashboard/data/repositories/dashboard_repository.dart';
import '../../features/sales/data/repositories/sales_repository.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ApiClient(), permanent: true);
    Get.put(CatalogRepository(Get.find<ApiClient>()), permanent: true);
    Get.put(DashboardRepository(Get.find<ApiClient>()), permanent: true);
    Get.put(SalesRepository(Get.find<ApiClient>()), permanent: true);
  }
}
