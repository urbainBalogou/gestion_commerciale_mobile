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
    required this.marque,
    required this.modele,
    required this.stockage,
    required this.couleur,
    required this.reference,
    required this.etat,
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
  final String marque;
  final String modele;
  final String? stockage;
  final String? couleur;
  final String? reference;
  final String etat;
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
      marque: asString(json['marque']),
      modele: asString(json['modele']),
      stockage: asString(json['stockage']).isEmpty ? null : asString(json['stockage']),
      couleur: asString(json['couleur']).isEmpty ? null : asString(json['couleur']),
      reference: asString(json['reference']).isEmpty ? null : asString(json['reference']),
      etat: asString(json['etat']),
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
