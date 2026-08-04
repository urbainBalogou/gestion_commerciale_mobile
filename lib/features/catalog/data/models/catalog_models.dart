import '../../../../core/utils/parsing.dart';

class ClientModel {
  ClientModel({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.nomComplet,
    this.telephone,
    this.adresse,
  });

  final int id;
  final String nom;
  final String prenom;
  final String nomComplet;
  final String? telephone;
  final String? adresse;

  factory ClientModel.fromJson(Map<String, dynamic> json) {
    return ClientModel(
      id: asInt(json['id']),
      nom: asString(json['nom']),
      prenom: asString(json['prenom']),
      nomComplet: asString(json['nom_complet']).isNotEmpty
          ? asString(json['nom_complet'])
          : '${asString(json['nom'])} ${asString(json['prenom'])}'.trim(),
      telephone: asString(json['telephone']).isEmpty ? null : asString(json['telephone']),
      adresse: asString(json['adresse']).isEmpty ? null : asString(json['adresse']),
    );
  }
}

class ProductModel {
  ProductModel({
    required this.id,
    required this.nom,
    required this.categorie,
    required this.unite,
    required this.reference,
    required this.caracteristiques,
    required this.resume,
    required this.prixAchat,
    required this.prixVente,
    required this.stock,
    required this.seuilAlerte,
    required this.stockFaible,
    required this.enRupture,
    required this.actif,
  });

  final int id;
  final String nom;
  final String? categorie;
  final String unite;
  final String? reference;
  final Map<String, dynamic> caracteristiques;
  final String resume;
  final double prixAchat;
  final double prixVente;
  final int stock;
  final int seuilAlerte;
  final bool stockFaible;
  final bool enRupture;
  final bool actif;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: asInt(json['id']),
      nom: asString(json['nom']),
      categorie: asString(json['categorie']).isEmpty ? null : asString(json['categorie']),
      unite: asString(json['unite']),
      reference: asString(json['reference']).isEmpty ? null : asString(json['reference']),
      caracteristiques: json['caracteristiques'] is Map
          ? Map<String, dynamic>.from(json['caracteristiques'] as Map)
          : const {},
      resume: asString(json['resume']),
      prixAchat: asDouble(json['prix_achat']),
      prixVente: asDouble(json['prix_vente']),
      stock: asInt(json['stock']),
      seuilAlerte: asInt(json['seuil_alerte']),
      stockFaible: asBool(json['stock_faible']),
      enRupture: asBool(json['en_rupture']),
      actif: asBool(json['actif']),
    );
  }
}
