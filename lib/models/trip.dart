// lib/models/trip.dart

import 'package:co_trajet/models/booking.dart';
import 'package:flutter/foundation.dart';

/// Représente les informations partielles du conducteur qui sont "populées" par l'API.
@immutable
class TripDriver {
  final String id;
  final String nom;
  final String? email;

  const TripDriver({
    required this.id,
    required this.nom,
    this.email,
  });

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

/// Représente un trajet, aligné sur le modèle `Trip.model.js` du backend.
@immutable
class Trip {
  final String id;
  final String villeDepart;
  final String villeArrivee;
  final DateTime dateDepart;
  final int placesDisponibles;
  final double prix;
  final String status; // 'upcoming', 'completed', 'cancelled'
  final TripDriver conducteur;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Booking>? bookings;

  const Trip({
    required this.id,
    required this.villeDepart,
    required this.villeArrivee,
    required this.dateDepart,
    required this.placesDisponibles,
    required this.prix,
    this.status = 'upcoming',
    required this.conducteur,
    required this.createdAt,
    required this.updatedAt,
    this.bookings,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    if (json['conducteur'] == null || json['conducteur'] is! Map<String, dynamic>) {
      throw FormatException("Le champ 'conducteur' est manquant ou invalide.", json);
    }
    List<Booking>? parsedBookings;
    if (json['bookings'] != null && json['bookings'] is List) {
      parsedBookings = (json['bookings'] as List)
          .map((b) => Booking.fromJson(b))
          .toList();
    }
    
    return Trip(
      id: json['_id'] ?? '',
      villeDepart: json['villeDepart'] ?? 'N/A',
      villeArrivee: json['villeArrivee'] ?? 'N/A',
      dateDepart: json['dateDepart'] != null ? DateTime.parse(json['dateDepart']) : DateTime.now(),
      placesDisponibles: json['placesDisponibles'] ?? 0,
      prix: (json['prix'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'upcoming',
      conducteur: TripDriver.fromJson(json['conducteur']),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.now(),
      bookings: parsedBookings,
    );
  }
  
  Map<String, dynamic> toJson() => {
    '_id': id,
    'villeDepart': villeDepart,
    'villeArrivee': villeArrivee,
    'dateDepart': dateDepart.toIso8601String(),
    'placesDisponibles': placesDisponibles,
    'prix': prix,
    'status': status,
    'conducteur': conducteur.toJson(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  /// Prépare le JSON pour la requête de création d'un trajet.
  Map<String, dynamic> toJsonForCreation() => {
    'villeDepart': villeDepart,
    'villeArrivee': villeArrivee,
    'dateDepart': dateDepart.toIso8601String(),
    'placesDisponibles': placesDisponibles,
    'prix': prix,
  };

  // Constructeur partiel pour les cas où l'API ne renvoie qu'un ID.
  Trip.partial({
    required this.id,
  })  : villeDepart = '',
        villeArrivee = '',
        dateDepart = DateTime(0),
        placesDisponibles = 0,
        prix = 0.0,
        status = 'upcoming',
        conducteur = const TripDriver(id: '', nom: ''),
        createdAt = DateTime(0),
        updatedAt = DateTime(0),
        bookings = [];

  // Helpers pour vérifier les statuts
  bool get isUpcoming => status == 'upcoming';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
  bool get canLeaveReview => isCompleted;
}