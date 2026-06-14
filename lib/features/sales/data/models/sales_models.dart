import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/parsing.dart';
import '../../../catalog/data/models/catalog_models.dart';

class SaleModel {
  SaleModel({
    required this.id,
    required this.numeroFacture,
    required this.total,
    required this.remise,
    required this.montantPaye,
    required this.reste,
    required this.statut,
    required this.modePaiement,
    required this.client,
    required this.lignes,
    required this.paiements,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.nombreLignes,
    this.quantiteTotale,
  });

  final int id;
  final String numeroFacture;
  final double total;
  final double remise;
  final double montantPaye;
  final double reste;
  final String statut;
  final String modePaiement;
  final ClientModel? client;
  final List<SaleLineModel> lignes;
  final List<SalePaymentModel> paiements;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? nombreLignes;
  final int? quantiteTotale;

  String get clientLabel => client?.nomComplet ?? 'Client Anonyme';
  String get totalLabel => formatCurrency(total);

  factory SaleModel.fromJson(Map<String, dynamic> json) {
    return SaleModel(
      id: asInt(json['id']),
      numeroFacture: asString(json['numero_facture']),
      total: asDouble(json['total']),
      remise: asDouble(json['remise']),
      montantPaye: asDouble(json['montant_paye']),
      reste: asDouble(json['reste']),
      statut: asString(json['statut']),
      modePaiement: asString(json['mode_paiement']),
      client: json['client'] is Map<String, dynamic>
          ? ClientModel.fromJson(json['client'] as Map<String, dynamic>)
          : (json['client'] is Map ? ClientModel.fromJson(Map<String, dynamic>.from(json['client'] as Map)) : null),
      lignes: ((json['lignes'] as List<dynamic>? ?? const []))
          .map((item) => SaleLineModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      paiements: ((json['paiements'] as List<dynamic>? ?? const []))
          .map((item) => SalePaymentModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      notes: asString(json['notes']).isEmpty ? null : asString(json['notes']),
      createdAt: asDateTime(json['created_at']),
      updatedAt: asDateTime(json['updated_at']),
      nombreLignes: json['nombre_lignes'] == null ? null : asInt(json['nombre_lignes']),
      quantiteTotale: json['quantite_totale'] == null ? null : asInt(json['quantite_totale']),
    );
  }
}

class SaleLineModel {
  SaleLineModel({
    required this.id,
    required this.quantite,
    required this.prixUnitaire,
    required this.totalLigne,
    this.produit,
  });

  final int id;
  final int quantite;
  final double prixUnitaire;
  final double totalLigne;
  final ProductModel? produit;

  factory SaleLineModel.fromJson(Map<String, dynamic> json) {
    return SaleLineModel(
      id: asInt(json['id']),
      quantite: asInt(json['quantite']),
      prixUnitaire: asDouble(json['prix_unitaire']),
      totalLigne: asDouble(json['total_ligne']),
      produit: json['produit'] is Map<String, dynamic>
          ? ProductModel.fromJson(json['produit'] as Map<String, dynamic>)
          : (json['produit'] is Map ? ProductModel.fromJson(Map<String, dynamic>.from(json['produit'] as Map)) : null),
    );
  }
}

class SalePaymentModel {
  SalePaymentModel({
    required this.id,
    required this.montant,
    required this.modePaiement,
    this.datePaiement,
    this.createdAt,
  });

  final int id;
  final double montant;
  final String modePaiement;
  final DateTime? datePaiement;
  final DateTime? createdAt;

  factory SalePaymentModel.fromJson(Map<String, dynamic> json) {
    return SalePaymentModel(
      id: asInt(json['id']),
      montant: asDouble(json['montant']),
      modePaiement: asString(json['mode_paiement']),
      datePaiement: asDateTime(json['date_paiement']),
      createdAt: asDateTime(json['created_at']),
    );
  }
}

class CreateSalePayload {
  CreateSalePayload({
    required this.modePaiement,
    required this.produits,
    this.clientId,
    this.remise,
    this.notes,
  });

  final int? clientId;
  final String modePaiement;
  final double? remise;
  final String? notes;
  final List<CreateSaleLinePayload> produits;

  Map<String, dynamic> toJson() {
    return {
      'client_id': clientId,
      'mode_paiement': modePaiement,
      'remise': remise,
      'notes': notes,
      'produits': produits.map((item) => item.toJson()).toList(),
    }..removeWhere((key, value) => value == null || (value is String && value.trim().isEmpty));
  }
}

class CreateSaleLinePayload {
  CreateSaleLinePayload({
    required this.produitId,
    required this.quantite,
    required this.prix,
  });

  final int produitId;
  final int quantite;
  final double prix;

  Map<String, dynamic> toJson() {
    return {
      'produit_id': produitId,
      'quantite': quantite,
      'prix': prix,
    };
  }
}

class CreatePaymentPayload {
  CreatePaymentPayload({
    required this.montant,
    required this.modePaiement,
    this.datePaiement,
  });

  final double montant;
  final String modePaiement;
  final String? datePaiement;

  Map<String, dynamic> toJson() {
    return {
      'montant': montant,
      'mode_paiement': modePaiement,
      'date_paiement': datePaiement,
    }..removeWhere((key, value) => value == null || (value is String && value.trim().isEmpty));
  }
}
