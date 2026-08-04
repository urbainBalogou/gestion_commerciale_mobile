import 'package:get/get.dart';

import '../../features/auth/presentation/controllers/boutique_selector_controller.dart';
import '../../features/auth/presentation/controllers/login_controller.dart';
import '../../features/auth/presentation/controllers/mobile_session_controller.dart';
import '../../features/auth/presentation/controllers/splash_controller.dart';
import '../../features/auth/presentation/pages/boutique_selector_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/catalog/data/repositories/catalog_repository.dart';
import '../../features/catalog/presentation/controllers/catalog_controller.dart';
import '../../features/dashboard/data/repositories/dashboard_repository.dart';
import '../../features/dashboard/presentation/controllers/dashboard_controller.dart';
import '../../features/home/presentation/controllers/home_controller.dart';
import '../../features/home/presentation/pages/home_shell_page.dart';
import '../../features/sales/data/repositories/sales_repository.dart';
import '../../features/sales/presentation/controllers/create_sale_controller.dart';
import '../../features/sales/presentation/controllers/sale_detail_controller.dart';
import '../../features/sales/presentation/controllers/sales_controller.dart';
import '../../features/sales/presentation/pages/create_sale_page.dart';
import '../../features/sales/presentation/pages/sale_detail_page.dart';
import 'app_routes.dart';

class AppPages {
  static final routes = <GetPage<dynamic>>[
    GetPage(
      name: AppRoutes.splash,
      page: SplashPage.new,
      binding: BindingsBuilder(() {
        Get.put(SplashController(Get.find<MobileSessionController>()));
      }),
    ),
    GetPage(
      name: AppRoutes.login,
      page: LoginPage.new,
      binding: BindingsBuilder(() {
        Get.put(LoginController(Get.find<MobileSessionController>()));
      }),
    ),
    GetPage(
      name: AppRoutes.boutiqueSelector,
      page: BoutiqueSelectorPage.new,
      binding: BindingsBuilder(() {
        Get.put(
          BoutiqueSelectorController(Get.find<MobileSessionController>()),
        );
      }),
    ),
    GetPage(
      name: AppRoutes.home,
      page: HomeShellPage.new,
      binding: BindingsBuilder(() {
        Get.lazyPut(() => HomeController(Get.find<MobileSessionController>()));
        Get.lazyPut(
          () => DashboardController(Get.find<DashboardRepository>()),
          fenix: true,
        );
        Get.lazyPut(
          () => SalesController(Get.find<SalesRepository>()),
          fenix: true,
        );
        Get.lazyPut(
          () => CatalogController(Get.find<CatalogRepository>()),
          fenix: true,
        );
      }),
    ),
    GetPage(
      name: AppRoutes.createSale,
      page: CreateSalePage.new,
      binding: BindingsBuilder(() {
        Get.lazyPut(
          () => CreateSaleController(
            Get.find<CatalogRepository>(),
            Get.find<SalesRepository>(),
          ),
        );
      }),
    ),
    GetPage(
      name: AppRoutes.saleDetail,
      page: SaleDetailPage.new,
      binding: BindingsBuilder(() {
        final id = int.tryParse(Get.parameters['id'] ?? '');
        if (id == null) {
          throw ArgumentError('Identifiant de vente invalide.');
        }

        Get.put(
          SaleDetailController(
            saleId: id,
            salesRepository: Get.find<SalesRepository>(),
          ),
        );
      }),
    ),
  ];
}
