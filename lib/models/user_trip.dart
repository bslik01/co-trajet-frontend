// lib/models/user.dart

import 'package:flutter/foundation.dart';
import 'chauffeur_profile.dart'; // IMPORTANT : On importe le profil chauffeur

/// Modèle représentant un utilisateur de l'application.
/// Il est aligné sur le `User.model.js` du backend et est utilisé pour
/// stocker les informations de l'utilisateur actuellement authentifié.
@immutable
class User {
  final String id;
  final String nom;
  final String email;
  final String role; // 'passager', 'chauffeur', 'admin'
  final bool isChauffeurVerified;
  // CORRECTION MAJEURE : Intégration de l'objet complexe ChauffeurProfile.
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

  /// Crée une instance de User à partir d'un map JSON reçu de l'API.
  /// Ce format est renvoyé par les routes /login, /register, et /users/me.
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? '',
      nom: json['nom'] ?? 'Utilisateur inconnu',
      email: json['email'] ?? '',
      role: json['role'] ?? 'passager',
      isChauffeurVerified: json['isChauffeurVerified'] ?? false,
      // On délègue la création de l'objet ChauffeurProfile à son propre constructeur.
      // Le profil peut être absent si l'utilisateur n'a jamais commencé de demande.
      chauffeurProfile: json['chauffeurProfile'] != null
          ? ChauffeurProfile.fromJson(json['chauffeurProfile'])
          : null,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.now(),
    );
  }

  /// Convertit l'objet User en map JSON.
  Map<String, dynamic> toJson() => {
    '_id': id,
    'nom': nom,
    'email': email,
    'role': role,
    'isChauffeurVerified': isChauffeurVerified,
    'chauffeurProfile': chauffeurProfile?.toJsonForRequest(), // Utilise la méthode adaptée du profil
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  // --- Helpers ---
  
  /// Helper pour vérifier si l'utilisateur est un chauffeur actif.
  bool get isChauffeur => role == 'chauffeur' && isChauffeurVerified;

  /// Helper pour vérifier si l'utilisateur est un administrateur.
  bool get isAdmin => role == 'admin';
}