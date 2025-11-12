// lib/models/trip.dart

import 'package:flutter/foundation.dart';

/// Représente les informations partielles du conducteur qui sont "populées" par l'API.
/// L'API ne renvoie pas l'objet User complet, mais seulement certains champs.
@immutable
class TripDriver {
  final String id;
  final String nom;
  // L'email peut être nul selon la route API appelée.
  final String? email;

  const TripDriver({
    required this.id,
    required this.nom,
    this.email,
  });

  /// Crée une instance à partir d'un map JSON (l'objet 'conducteur' imbriqué).
  factory TripDriver.fromJson(Map<String, dynamic> json) {
    return TripDriver(
      id: json['_id'] ?? '',
      nom: json['nom'] ?? 'Conducteur inconnu',
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'nom': nom,
    'email': email,
  };
}

/// Représente un trajet, aligné avec le modèle `Trip.model.js` du backend.
@immutable
class Trip {
  final String id;
  final String villeDepart;
  final String villeArrivee;
  final DateTime dateDepart;
  final int placesDisponibles;
  final double prix;
  // CORRECTION MAJEURE : 'conducteur' n'est pas un String mais un objet.
  final TripDriver conducteur;

  const Trip({
    required this.id,
    required this.villeDepart,
    required this.villeArrivee,
    required this.dateDepart,
    required this.placesDisponibles,
    required this.prix,
    required this.conducteur,
  });

  /// Crée une instance de Trip à partir d'un map JSON reçu de l'API.
  factory Trip.fromJson(Map<String, dynamic> json) {
    // Vérification de sécurité : le champ 'conducteur' doit être un objet.
    if (json['conducteur'] == null || json['conducteur'] is! Map<String, dynamic>) {
      throw FormatException(
        "Le champ 'conducteur' est manquant ou n'est pas un objet valide dans le JSON du trajet.",
        json,
      );
    }
    
    return Trip(
      id: json['_id'] ?? '',
      villeDepart: json['villeDepart'] ?? 'Non spécifié',
      villeArrivee: json['villeArrivee'] ?? 'Non spécifié',
      // AMÉLIORATION : Gestion plus sûre du parsing de la date.
      dateDepart: json['dateDepart'] != null
          ? DateTime.parse(json['dateDepart'])
          : DateTime.now(),
      placesDisponibles: json['placesDisponibles'] ?? 0,
      // AMÉLIORATION : Conversion plus sûre pour le prix.
      prix: (json['prix'] as num?)?.toDouble() ?? 0.0,
      // CORRECTION MAJEURE : On parse l'objet 'conducteur' imbriqué.
      conducteur: TripDriver.fromJson(json['conducteur']),
    );
  }

  /// Convertit l'objet Trip en map JSON.
  Map<String, dynamic> toJson() => {
    '_id': id,
    'villeDepart': villeDepart,
    'villeArrivee': villeArrivee,
    'dateDepart': dateDepart.toIso8601String(),
    'placesDisponibles': placesDisponibles,
    'prix': prix,
    'conducteur': conducteur.toJson(),
  };
}