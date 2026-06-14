import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/parsing.dart';
import '../../../catalog/data/models/catalog_models.dart';
import '../../../catalog/data/repositories/catalog_repository.dart';
import '../../../catalog/presentation/controllers/catalog_controller.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../data/models/sales_models.dart';
import '../../data/repositories/sales_repository.dart';
import 'sales_controller.dart';

class CreateSaleController extends GetxController {
  CreateSaleController(
    this._catalogRepository,
    this._salesRepository,
  );

  final CatalogRepository _catalogRepository;
  final SalesRepository _salesRepository;

  final clients = <ClientModel>[].obs;
  final products = <ProductModel>[].obs;
  final draftLines = <DraftSaleLine>[].obs;
  final selectedClient = Rxn<ClientModel>();
  final anonymousSale = true.obs;
  final selectedPaymentMode = 'cash'.obs;
  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final errorMessage = RxnString();
  final notesController = TextEditingController();
  final remiseController = TextEditingController(text: '0');
  final remiseValue = 0.0.obs;

  final paymentModes = const [
    'cash',
    'mobile money',
    'carte',
    'virement',
  ];

  @override
  void onInit() {
    super.onInit();
    remiseController.addListener(_syncRemise);
    loadCatalog();
  }

  @override
  void onClose() {
    notesController.dispose();
    remiseController.dispose();
    super.onClose();
  }

  double get subtotal => draftLines.fold(0, (sum, item) => sum + item.lineTotal);

  double get total => (subtotal - remiseValue.value).clamp(0, double.infinity).toDouble();

  Future<void> loadCatalog() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final values = await Future.wait([
        _catalogRepository.fetchClients(),
        _catalogRepository.fetchProducts(),
      ]);

      clients.assignAll(values[0] as List<ClientModel>);
      products.assignAll(values[1] as List<ProductModel>);
    } on ApiException catch (error) {
      errorMessage.value = error.message;
    } finally {
      isLoading.value = false;
    }
  }

  void toggleAnonymous(bool value) {
    anonymousSale.value = value;
    if (value) {
      selectedClient.value = null;
    }
  }

  void selectClient(ClientModel? client) {
    selectedClient.value = client;
  }

  void selectPaymentMode(String? mode) {
    if (mode != null) {
      selectedPaymentMode.value = mode;
    }
  }

  void addProduct(ProductModel product) {
    final index = draftLines.indexWhere((line) => line.product.id == product.id);

    if (index >= 0) {
      final current = draftLines[index];
      draftLines[index] = current.copyWith(quantity: current.quantity + 1);
    } else {
      draftLines.add(
        DraftSaleLine(
          product: product,
          quantity: 1,
          unitPrice: product.prixVente,
        ),
      );
    }
  }

  void increaseQuantity(DraftSaleLine line) {
    _updateLine(
      line,
      line.copyWith(quantity: line.quantity + 1),
    );
  }

  void decreaseQuantity(DraftSaleLine line) {
    if (line.quantity <= 1) {
      removeLine(line);
      return;
    }

    _updateLine(
      line,
      line.copyWith(quantity: line.quantity - 1),
    );
  }

  void updateUnitPrice(DraftSaleLine line, double unitPrice) {
    _updateLine(line, line.copyWith(unitPrice: unitPrice));
  }

  void removeLine(DraftSaleLine line) {
    draftLines.removeWhere((item) => item.product.id == line.product.id);
  }

  Future<SaleModel?> submitSale() async {
    if (draftLines.isEmpty) {
      Get.snackbar('Panier vide', 'Ajoutez au moins un produit avant de valider.');
      return null;
    }

    if (!anonymousSale.value && selectedClient.value == null) {
      Get.snackbar('Client requis', 'Selectionnez un client ou activez la vente anonyme.');
      return null;
    }

    if (remiseValue.value > subtotal) {
      Get.snackbar('Remise invalide', 'La remise ne peut pas depasser le montant du panier.');
      return null;
    }

    isSubmitting.value = true;

    try {
      final sale = await _salesRepository.createSale(
        CreateSalePayload(
          clientId: anonymousSale.value ? null : selectedClient.value?.id,
          modePaiement: selectedPaymentMode.value,
          remise: remiseValue.value,
          notes: notesController.text.trim(),
          produits: draftLines
              .map(
                (line) => CreateSaleLinePayload(
                  produitId: line.product.id,
                  quantite: line.quantity,
                  prix: line.unitPrice,
                ),
              )
              .toList(),
        ),
      );

      _refreshRegisteredControllers();
      resetForm();

      Get.snackbar('Vente enregistree', 'La facture ${sale.numeroFacture} a ete creee.');
      Get.offNamed(AppRoutes.saleDetailPath(sale.id));

      return sale;
    } on ApiException catch (error) {
      Get.snackbar('Erreur', error.message);
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }

  void resetForm() {
    draftLines.clear();
    selectedClient.value = null;
    anonymousSale.value = true;
    selectedPaymentMode.value = paymentModes.first;
    notesController.clear();
    remiseController.text = '0';
  }

  void _syncRemise() {
    remiseValue.value = asDouble(remiseController.text.replaceAll(',', '.'));
  }

  void _updateLine(DraftSaleLine oldLine, DraftSaleLine newLine) {
    final index = draftLines.indexWhere((item) => item.product.id == oldLine.product.id);
    if (index >= 0) {
      draftLines[index] = newLine;
    }
  }

  void _refreshRegisteredControllers() {
    if (Get.isRegistered<SalesController>()) {
      Get.find<SalesController>().fetchSales(silent: true);
    }

    if (Get.isRegistered<DashboardController>()) {
      Get.find<DashboardController>().fetchDashboard(silent: true);
    }

    if (Get.isRegistered<CatalogController>()) {
      Get.find<CatalogController>().fetchCatalog(silent: true);
    }
  }
}

class DraftSaleLine {
  DraftSaleLine({
    required this.product,
    required this.quantity,
    required this.unitPrice,
  });

  final ProductModel product;
  final int quantity;
  final double unitPrice;

  double get lineTotal => quantity * unitPrice;

  DraftSaleLine copyWith({
    int? quantity,
    double? unitPrice,
  }) {
    return DraftSaleLine(
      product: product,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
    );
  }
}
