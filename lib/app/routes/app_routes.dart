abstract class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const boutiqueSelector = '/boutiques';
  static const home = '/home';
  static const createSale = '/sales/create';
  static const saleDetail = '/sales/:id';

  static String saleDetailPath(int id) => '/sales/$id';
}
