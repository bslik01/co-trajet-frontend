// lib/models/booking.dart

import 'trip.dart';
import 'user.dart';

class Booking {
  final String id;
  final Trip trip;
  final User passenger;
  final int seatsBooked;
  final String status; // 'en_attente', 'confirmee', 'refusee', 'annulee_passager', 'annulee_conducteur'
  final double totalPrice;
  final String paymentStatus; // 'non_paye', 'paye'
  final String paymentMethod; // 'especes', 'mobile_money'
  final DateTime? paidAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  Booking({
    required this.id,
    required this.trip,
    required this.passenger,
    required this.seatsBooked,
    required this.status,
    required this.totalPrice,
    this.paymentStatus = 'non_paye',
    this.paymentMethod = 'especes',
    this.paidAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    // Le backend peut renvoyer soit l'objet trip complet (populé), soit juste son ID.
    // On doit gérer les deux cas.
    final tripData = json['trip'];
    final Trip parsedTrip;
    if (tripData is Map<String, dynamic>) {
      parsedTrip = Trip.fromJson(tripData);
    } else {
      // Si ce n'est qu'un ID, on crée un objet Trip partiel.
      // C'est un cas de secours, idéalement l'API popule toujours.
      parsedTrip = Trip.partial(id: tripData.toString());
    }

    // De même pour le passager.
    final passengerData = json['passenger'];
    final User parsedPassenger;
    if (passengerData is Map<String, dynamic>) {
      parsedPassenger = User.fromJson(passengerData);
    } else {
      parsedPassenger = User.partial(id: passengerData.toString());
    }

    return Booking(
      id: json['_id'] ?? '',
      trip: parsedTrip,
      passenger: parsedPassenger,
      seatsBooked: json['seatsBooked'] ?? 1,
      status: json['status'] ?? 'en_attente',
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      paymentStatus: json['paymentStatus'] ?? 'non_paye',
      paymentMethod: json['paymentMethod'] ?? 'especes',
      paidAt: json['paidAt'] != null ? DateTime.parse(json['paidAt']) : null,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'trip': trip.id,
    'passenger': passenger.id,
    'seatsBooked': seatsBooked,
    'status': status,
    'totalPrice': totalPrice,
    'paymentStatus': paymentStatus,
    'paymentMethod': paymentMethod,
    if (paidAt != null) 'paidAt': paidAt!.toIso8601String(),
  };

  // Helpers pour vérifier les statuts
  bool get isEnAttente => status == 'en_attente';
  bool get isConfirmee => status == 'confirmee';
  bool get isRefusee => status == 'refusee';
  bool get isAnnulee => status.startsWith('annulee_');
  bool get isPaye => paymentStatus == 'paye';
  bool get isEspeces => paymentMethod == 'especes';
}