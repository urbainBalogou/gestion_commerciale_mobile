import '../../../../core/utils/parsing.dart';

class AuthUserModel {
  AuthUserModel({
    required this.id,
    required this.name,
    this.username,
    this.email,
    this.telephone,
  });

  final int id;
  final String name;
  final String? username;
  final String? email;
  final String? telephone;

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: asInt(json['id']),
      name: asString(json['name']),
      username: asString(json['username']).isEmpty ? null : asString(json['username']),
      email: asString(json['email']).isEmpty ? null : asString(json['email']),
      telephone: asString(json['telephone']).isEmpty ? null : asString(json['telephone']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'telephone': telephone,
    };
  }
}

class BoutiqueRoleModel {
  BoutiqueRoleModel({
    required this.id,
    required this.nom,
    required this.couleur,
  });

  final int id;
  final String nom;
  final String couleur;

  factory BoutiqueRoleModel.fromJson(Map<String, dynamic> json) {
    return BoutiqueRoleModel(
      id: asInt(json['id']),
      nom: asString(json['nom']),
      couleur: asString(json['couleur']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'couleur': couleur,
    };
  }
}

class BoutiqueAccessModel {
  BoutiqueAccessModel({
    required this.id,
    required this.nom,
    required this.slug,
    this.telephone,
    this.email,
    this.adresse,
    this.logoUrl,
    this.role,
    required this.canAccessMobile,
    required this.actif,
  });

  final int id;
  final String nom;
  final String slug;
  final String? telephone;
  final String? email;
  final String? adresse;
  final String? logoUrl;
  final BoutiqueRoleModel? role;
  final bool canAccessMobile;
  final bool actif;

  factory BoutiqueAccessModel.fromJson(Map<String, dynamic> json) {
    final roleJson = json['role'];

    return BoutiqueAccessModel(
      id: asInt(json['id']),
      nom: asString(json['nom']),
      slug: asString(json['slug']),
      telephone: asString(json['telephone']).isEmpty ? null : asString(json['telephone']),
      email: asString(json['email']).isEmpty ? null : asString(json['email']),
      adresse: asString(json['adresse']).isEmpty ? null : asString(json['adresse']),
      logoUrl: asString(json['logo_url']).isEmpty ? null : asString(json['logo_url']),
      role: roleJson is Map<String, dynamic>
          ? BoutiqueRoleModel.fromJson(roleJson)
          : roleJson is Map
              ? BoutiqueRoleModel.fromJson(Map<String, dynamic>.from(roleJson))
              : null,
      canAccessMobile: asBool(json['can_access_mobile']),
      actif: asBool(json['actif']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'slug': slug,
      'telephone': telephone,
      'email': email,
      'adresse': adresse,
      'logo_url': logoUrl,
      'role': role?.toJson(),
      'can_access_mobile': canAccessMobile,
      'actif': actif,
    };
  }
}

class AuthSessionModel {
  AuthSessionModel({
    required this.token,
    required this.user,
    required this.boutiques,
    required this.currentBoutique,
  });

  final String token;
  final AuthUserModel user;
  final List<BoutiqueAccessModel> boutiques;
  final BoutiqueAccessModel currentBoutique;

  bool get hasMultipleBoutiques => boutiques.length > 1;

  factory AuthSessionModel.fromResponse(
    Map<String, dynamic> json, {
    String? fallbackToken,
  }) {
    final boutiques = (json['boutiques'] as List<dynamic>? ?? const [])
        .map((item) => BoutiqueAccessModel.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();

    final currentBoutiqueJson = Map<String, dynamic>.from(
      json['current_boutique'] as Map? ?? const {},
    );

    final token = asString(json['token']).isNotEmpty ? asString(json['token']) : fallbackToken;

    if (token == null || token.isEmpty) {
      throw ArgumentError('Jeton de session mobile manquant.');
    }

    return AuthSessionModel(
      token: token,
      user: AuthUserModel.fromJson(Map<String, dynamic>.from(json['user'] as Map? ?? const {})),
      boutiques: boutiques,
      currentBoutique: BoutiqueAccessModel.fromJson(currentBoutiqueJson),
    );
  }

  factory AuthSessionModel.fromStorage(Map<String, dynamic> json) {
    return AuthSessionModel.fromResponse(json, fallbackToken: asString(json['token']));
  }

  AuthSessionModel copyWith({
    String? token,
    AuthUserModel? user,
    List<BoutiqueAccessModel>? boutiques,
    BoutiqueAccessModel? currentBoutique,
  }) {
    return AuthSessionModel(
      token: token ?? this.token,
      user: user ?? this.user,
      boutiques: boutiques ?? this.boutiques,
      currentBoutique: currentBoutique ?? this.currentBoutique,
    );
  }

  Map<String, dynamic> toStorage() {
    return {
      'token': token,
      'user': user.toJson(),
      'boutiques': boutiques.map((boutique) => boutique.toJson()).toList(),
      'current_boutique': currentBoutique.toJson(),
    };
  }
}
