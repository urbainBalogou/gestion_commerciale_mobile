import '../../../../core/utils/parsing.dart';
import '../../../sales/data/models/sales_models.dart';

class DashboardSummaryModel {
  DashboardSummaryModel({
    required this.periodLabel,
    required this.chiffreAffaires,
    required this.encaisse,
    required this.resteAEncaisser,
    required this.beneficeEstime,
    required this.panierMoyen,
    required this.ventesCount,
    required this.clientsActifs,
    required this.articlesVendus,
    required this.statusBreakdown,
    required this.paymentBreakdown,
    required this.stockAlerts,
    required this.trend,
    required this.topProducts,
    required this.recentSales,
  });

  final String periodLabel;
  final double chiffreAffaires;
  final double encaisse;
  final double resteAEncaisser;
  final double beneficeEstime;
  final double panierMoyen;
  final int ventesCount;
  final int clientsActifs;
  final int articlesVendus;
  final List<StatusBreakdownModel> statusBreakdown;
  final List<PaymentBreakdownModel> paymentBreakdown;
  final StockAlertsModel stockAlerts;
  final List<TrendPointModel> trend;
  final List<TopProductModel> topProducts;
  final List<SaleModel> recentSales;

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    final totals = Map<String, dynamic>.from(json['totals'] as Map? ?? const {});
    final counts = Map<String, dynamic>.from(json['counts'] as Map? ?? const {});

    return DashboardSummaryModel(
      periodLabel: _buildPeriodLabel(Map<String, dynamic>.from(json['period'] as Map? ?? const {})),
      chiffreAffaires: asDouble(totals['chiffre_affaires']),
      encaisse: asDouble(totals['encaisse']),
      resteAEncaisser: asDouble(totals['reste_a_encaisser']),
      beneficeEstime: asDouble(totals['benefice_estime']),
      panierMoyen: asDouble(totals['panier_moyen']),
      ventesCount: asInt(counts['ventes']),
      clientsActifs: asInt(counts['clients_actifs']),
      articlesVendus: asInt(counts['articles_vendus']),
      statusBreakdown: ((json['status_breakdown'] as List<dynamic>? ?? const []))
          .map((item) => StatusBreakdownModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      paymentBreakdown: ((json['payment_breakdown'] as List<dynamic>? ?? const []))
          .map((item) => PaymentBreakdownModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      stockAlerts: StockAlertsModel.fromJson(
        Map<String, dynamic>.from(json['stock_alerts'] as Map? ?? const {}),
      ),
      trend: ((json['trend'] as List<dynamic>? ?? const []))
          .map((item) => TrendPointModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      topProducts: ((json['top_products'] as List<dynamic>? ?? const []))
          .map((item) => TopProductModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      recentSales: ((json['recent_sales'] as List<dynamic>? ?? const []))
          .map((item) => SaleModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
    );
  }

  static String _buildPeriodLabel(Map<String, dynamic> json) {
    final from = asString(json['from']);
    final to = asString(json['to']);

    if (from.isEmpty || to.isEmpty) {
      return 'Periode courante';
    }

    return '$from -> $to';
  }
}

class StatusBreakdownModel {
  StatusBreakdownModel({
    required this.statut,
    required this.ventes,
    required this.resteTotal,
  });

  final String statut;
  final int ventes;
  final double resteTotal;

  factory StatusBreakdownModel.fromJson(Map<String, dynamic> json) {
    return StatusBreakdownModel(
      statut: asString(json['statut']),
      ventes: asInt(json['ventes']),
      resteTotal: asDouble(json['reste_total']),
    );
  }
}

class PaymentBreakdownModel {
  PaymentBreakdownModel({
    required this.modePaiement,
    required this.transactions,
    required this.montantTotal,
  });

  final String modePaiement;
  final int transactions;
  final double montantTotal;

  factory PaymentBreakdownModel.fromJson(Map<String, dynamic> json) {
    return PaymentBreakdownModel(
      modePaiement: asString(json['mode_paiement']),
      transactions: asInt(json['transactions']),
      montantTotal: asDouble(json['montant_total']),
    );
  }
}

class StockAlertsModel {
  StockAlertsModel({
    required this.stockFaibleCount,
    required this.ruptureCount,
    required this.products,
  });

  final int stockFaibleCount;
  final int ruptureCount;
  final List<StockAlertProductModel> products;

  factory StockAlertsModel.fromJson(Map<String, dynamic> json) {
    return StockAlertsModel(
      stockFaibleCount: asInt(json['produits_en_stock_faible']),
      ruptureCount: asInt(json['produits_en_rupture']),
      products: ((json['produits'] as List<dynamic>? ?? const []))
          .map((item) => StockAlertProductModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
    );
  }
}

class StockAlertProductModel {
  StockAlertProductModel({
    required this.id,
    required this.nom,
    required this.stock,
    required this.seuilAlerte,
    this.reference,
  });

  final int id;
  final String nom;
  final int stock;
  final int seuilAlerte;
  final String? reference;

  factory StockAlertProductModel.fromJson(Map<String, dynamic> json) {
    return StockAlertProductModel(
      id: asInt(json['id']),
      nom: asString(json['nom']),
      stock: asInt(json['stock']),
      seuilAlerte: asInt(json['seuil_alerte']),
      reference: asString(json['reference']).isEmpty ? null : asString(json['reference']),
    );
  }
}

class TrendPointModel {
  TrendPointModel({
    required this.key,
    required this.label,
    required this.ventes,
    required this.chiffreAffaires,
    required this.encaisse,
  });

  final String key;
  final String label;
  final int ventes;
  final double chiffreAffaires;
  final double encaisse;

  factory TrendPointModel.fromJson(Map<String, dynamic> json) {
    return TrendPointModel(
      key: asString(json['key']),
      label: asString(json['label']),
      ventes: asInt(json['ventes']),
      chiffreAffaires: asDouble(json['chiffre_affaires']),
      encaisse: asDouble(json['encaisse']),
    );
  }
}

class TopProductModel {
  TopProductModel({
    required this.produitId,
    required this.nom,
    required this.stock,
    required this.stockFaible,
    required this.prixVente,
    required this.quantiteVendue,
    required this.chiffreAffaires,
    this.categorie,
    this.reference,
  });

  final int produitId;
  final String nom;
  final int stock;
  final bool stockFaible;
  final double prixVente;
  final int quantiteVendue;
  final double chiffreAffaires;
  final String? categorie;
  final String? reference;

  factory TopProductModel.fromJson(Map<String, dynamic> json) {
    return TopProductModel(
      produitId: asInt(json['produit_id']),
      nom: asString(json['nom']),
      stock: asInt(json['stock']),
      stockFaible: asBool(json['stock_faible']),
      prixVente: asDouble(json['prix_vente']),
      quantiteVendue: asInt(json['quantite_vendue']),
      chiffreAffaires: asDouble(json['chiffre_affaires']),
      categorie: asString(json['categorie']).isEmpty ? null : asString(json['categorie']),
      reference: asString(json['reference']).isEmpty ? null : asString(json['reference']),
    );
  }
}
