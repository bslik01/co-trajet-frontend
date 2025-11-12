// lib/models/chauffeur_profile.dart

import 'package:flutter/foundation.dart';

/// Représente l'état d'un document téléversé.
/// Correspond au `documentStatusSchema` du backend.
@immutable
class DocumentStatus {
  final String url;
  final String status; // 'not_submitted', 'pending', 'approved', 'rejected'
  final String rejectionReason;

  const DocumentStatus({
    this.url = '',
    this.status = 'not_submitted',
    this.rejectionReason = '',
  });

  /// Crée une instance à partir d'un map JSON.
  factory DocumentStatus.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const DocumentStatus(); // Retourne un objet vide si le JSON est nul
    }
    return DocumentStatus(
      url: json['url'] ?? '',
      status: json['status'] ?? 'not_submitted',
      rejectionReason: json['rejectionReason'] ?? '',
    );
  }

  /// Convertit l'instance en map JSON.
  /// Le backend attend un objet avec une clé 'url' pour la mise à jour.
  Map<String, dynamic> toJson() => {
    'url': url,
    // Le status et rejectionReason ne sont pas envoyés au serveur, ils sont en lecture seule.
  };
}

/// Représente les détails du véhicule.
/// Correspond au `chauffeurProfile.vehicleDetails` du backend.
@immutable
class VehicleDetails {
  final String make;
  final String model;
  final int? year; // CORRIGÉ : Ajout du champ 'year' qui manquait.
  final String color;
  final String licensePlate;

  const VehicleDetails({
    this.make = '',
    this.model = '',
    this.year,
    this.color = '',
    this.licensePlate = '',
  });

  factory VehicleDetails.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const VehicleDetails();
    }
    return VehicleDetails(
      make: json['make'] ?? '',
      model: json['model'] ?? '',
      year: json['year'],
      color: json['color'] ?? '',
      licensePlate: json['licensePlate'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'make': make,
    'model': model,
    'year': year,
    'color': color,
    'licensePlate': licensePlate,
  };
}

/// Contient les documents d'identité du chauffeur.
@immutable
class IdentityDocuments {
  final DocumentStatus idCard;
  final DocumentStatus driverLicense;
  final DocumentStatus profilePicture; // CORRIGÉ : Ajout de la photo de profil.

  const IdentityDocuments({
    required this.idCard,
    required this.driverLicense,
    required this.profilePicture,
  });
  
  factory IdentityDocuments.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return IdentityDocuments(
        idCard: const DocumentStatus(), 
        driverLicense: const DocumentStatus(), 
        profilePicture: const DocumentStatus()
      );
    }
    return IdentityDocuments(
      idCard: DocumentStatus.fromJson(json['idCard']),
      driverLicense: DocumentStatus.fromJson(json['driverLicense']),
      profilePicture: DocumentStatus.fromJson(json['profilePicture']),
    );
  }

  Map<String, dynamic> toJson() => {
    'idCard': idCard.toJson(),
    'driverLicense': driverLicense.toJson(),
    'profilePicture': profilePicture.toJson(),
  };
}

/// Contient les documents relatifs au véhicule.
@immutable
class VehicleDocuments {
  final DocumentStatus vehicleRegistration;  // Carte Grise
  final DocumentStatus technicalInspection;  // Visite Technique (AJOUTÉ)
  final DocumentStatus insuranceCertificate; // Attestation d'Assurance
  final DocumentStatus vehiclePictureFront;  // Photo avant (AJOUTÉ)
  final DocumentStatus vehiclePictureSide;   // Photo côté (AJOUTÉ)

  const VehicleDocuments({
    required this.vehicleRegistration,
    required this.technicalInspection,
    required this.insuranceCertificate,
    required this.vehiclePictureFront,
    required this.vehiclePictureSide,
  });

  factory VehicleDocuments.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return VehicleDocuments(
        vehicleRegistration: const DocumentStatus(),
        technicalInspection: const DocumentStatus(),
        insuranceCertificate: const DocumentStatus(),
        vehiclePictureFront: const DocumentStatus(),
        vehiclePictureSide: const DocumentStatus()
      );
    }
    return VehicleDocuments(
      vehicleRegistration: DocumentStatus.fromJson(json['vehicleRegistration']),
      technicalInspection: DocumentStatus.fromJson(json['technicalInspection']),
      insuranceCertificate: DocumentStatus.fromJson(json['insuranceCertificate']),
      vehiclePictureFront: DocumentStatus.fromJson(json['vehiclePictureFront']),
      vehiclePictureSide: DocumentStatus.fromJson(json['vehiclePictureSide']),
    );
  }

  Map<String, dynamic> toJson() => {
    'vehicleRegistration': vehicleRegistration.toJson(),
    'technicalInspection': technicalInspection.toJson(),
    'insuranceCertificate': insuranceCertificate.toJson(),
    'vehiclePictureFront': vehiclePictureFront.toJson(),
    'vehiclePictureSide': vehiclePictureSide.toJson(),
  };
}

/// Modèle principal pour le profil chauffeur.
/// Correspond au `chauffeurProfile` du modèle `User` du backend.
@immutable
class ChauffeurProfile {
  final String requestStatus; // 'none', 'pending', 'needs_revision', 'approved', 'rejected'
  final IdentityDocuments identityDocuments;
  final VehicleDetails vehicleDetails;
  final VehicleDocuments vehicleDocuments;
  final DateTime? submittedAt;

  const ChauffeurProfile({
    this.requestStatus = 'none',
    required this.identityDocuments,
    required this.vehicleDetails,
    required this.vehicleDocuments,
    this.submittedAt,
  });
  
  factory ChauffeurProfile.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      // Retourne un profil vide si l'utilisateur n'a jamais fait de demande.
      return ChauffeurProfile(
        identityDocuments: IdentityDocuments.fromJson(null),
        vehicleDetails: VehicleDetails.fromJson(null),
        vehicleDocuments: VehicleDocuments.fromJson(null),
      );
    }
    return ChauffeurProfile(
      requestStatus: json['requestStatus'] ?? 'none',
      identityDocuments: IdentityDocuments.fromJson(json['identityDocuments']),
      vehicleDetails: VehicleDetails.fromJson(json['vehicleDetails']),
      vehicleDocuments: VehicleDocuments.fromJson(json['vehicleDocuments']),
      submittedAt: json['submittedAt'] != null ? DateTime.parse(json['submittedAt']) : null,
    );
  }

  /// Prépare le JSON pour la requête POST /api/users/become-chauffeur
  Map<String, dynamic> toJsonForRequest() => {
    'identityDocuments': identityDocuments.toJson(),
    'vehicleDetails': vehicleDetails.toJson(),
    'vehicleDocuments': vehicleDocuments.toJson(),
  };
}