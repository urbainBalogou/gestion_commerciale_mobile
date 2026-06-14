abstract class AppRoutes {
  static const home = '/';
  static const createSale = '/sales/create';
  static const saleDetail = '/sales/:id';

  static String saleDetailPath(int id) => '/sales/$id';
}
