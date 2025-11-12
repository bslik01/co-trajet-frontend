// lib/models/user.dart

import 'package:flutter/foundation.dart';
import 'chauffeur_profile.dart'; // IMPORTANT : On importe le profil chauffeur

@immutable
class User {
  final String id;
  final String nom;
  final String email;
  final String role; // 'passager', 'chauffeur', 'admin'
  final bool isChauffeurVerified;
  final ChauffeurProfile? chauffeurProfile;
  final DateTime createdAt;
  final DateTime updatedAt;

  const User({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
    required this.isChauffeurVerified,
    this.chauffeurProfile,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? '',
      nom: json['nom'] ?? 'Utilisateur inconnu',
      email: json['email'] ?? '',
      role: json['role'] ?? 'passager',
      isChauffeurVerified: json['isChauffeurVerified'] ?? false,
      chauffeurProfile: json['chauffeurProfile'] != null
          ? ChauffeurProfile.fromJson(json['chauffeurProfile'])
          : null,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.now(),
    );
  }

  /// NOUVELLE MÉTHODE : Convertit l'objet User en map JSON.
  /// C'est cette méthode qui manquait et causait l'erreur.
  Map<String, dynamic> toJson() => {
    '_id': id,
    'nom': nom,
    'email': email,
    'role': role,
    'isChauffeurVerified': isChauffeurVerified,
    // On utilise la méthode de sérialisation du profil s'il existe.
    'chauffeurProfile': chauffeurProfile?.toJsonForRequest(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  // dans la classe User
  // Constructeur partiel.
  User.partial({
    required this.id,
  })  : nom = '',
        email = '',
        role = 'passager',
        isChauffeurVerified = false,
        chauffeurProfile = null,
        createdAt = DateTime(0),
        updatedAt = DateTime(0);  
  // --- Helpers ---
  bool get isChauffeur => role == 'chauffeur' && isChauffeurVerified;
  bool get isAdmin => role == 'admin';
}