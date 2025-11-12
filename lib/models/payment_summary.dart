// lib/models/payment_summary.dart

import 'package:flutter/foundation.dart';

/// Représente les statistiques de paiement
@immutable
class PaymentStatistics {
  final int totalBookings;
  final double totalToPay;
  final double totalPaid;
  final double totalPending;

  const PaymentStatistics({
    required this.totalBookings,
    required this.totalToPay,
    required this.totalPaid,
    required this.totalPending,
  });

  factory PaymentStatistics.fromJson(Map<String, dynamic> json) {
    return PaymentStatistics(
      totalBookings: json['totalBookings'] ?? 0,
      totalToPay: (json['totalToPay'] as num?)?.toDouble() ?? 0.0,
      totalPaid: (json['totalPaid'] as num?)?.toDouble() ?? 0.0,
      totalPending: (json['totalPending'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Représente un paiement individuel
@immutable
class PaymentItem {
  final String bookingId;
  final String tripFrom;
  final String tripTo;
  final DateTime tripDate;
  final String? driverName;
  final String? passengerName;
  final double amount;
  final String paymentStatus;
  final String paymentMethod;
  final DateTime? paidAt;

  const PaymentItem({
    required this.bookingId,
    required this.tripFrom,
    required this.tripTo,
    required this.tripDate,
    this.driverName,
    this.passengerName,
    required this.amount,
    required this.paymentStatus,
    required this.paymentMethod,
    this.paidAt,
  });

  factory PaymentItem.fromJson(Map<String, dynamic> json) {
    return PaymentItem(
      bookingId: json['bookingId'] ?? '',
      tripFrom: json['trip']?['from'] ?? '',
      tripTo: json['trip']?['to'] ?? '',
      tripDate: DateTime.parse(json['trip']?['date'] ?? DateTime.now().toIso8601String()),
      driverName: json['trip']?['driver'],
      passengerName: json['passenger'],
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentStatus: json['paymentStatus'] ?? 'non_paye',
      paymentMethod: json['paymentMethod'] ?? 'especes',
      paidAt: json['paidAt'] != null ? DateTime.parse(json['paidAt']) : null,
    );
  }

  bool get isPaid => paymentStatus == 'paye';
  bool get isEspeces => paymentMethod == 'especes';
}

/// Représente le récapitulatif de paiement d'une réservation
@immutable
class BookingPaymentSummary {
  final String bookingId;
  final String status;
  final Map<String, dynamic> trip;
  final Map<String, dynamic> passenger;
  final Map<String, dynamic> driver;
  final Map<String, dynamic> payment;
  final String instructions;

  const BookingPaymentSummary({
    required this.bookingId,
    required this.status,
    required this.trip,
    required this.passenger,
    required this.driver,
    required this.payment,
    required this.instructions,
  });

  factory BookingPaymentSummary.fromJson(Map<String, dynamic> json) {
    return BookingPaymentSummary(
      bookingId: json['bookingId'] ?? '',
      status: json['status'] ?? '',
      trip: json['trip'] ?? {},
      passenger: json['passenger'] ?? {},
      driver: json['driver'] ?? {},
      payment: json['payment'] ?? {},
      instructions: json['instructions'] ?? '',
    );
  }

  double get totalAmount => (payment['totalAmount'] as num?)?.toDouble() ?? 0.0;
  String get paymentStatus => payment['paymentStatus'] ?? 'non_paye';
  String get paymentMethod => payment['paymentMethod'] ?? 'especes';
  bool get isPaid => paymentStatus == 'paye';
}

/// Représente le récapitulatif global des paiements d'un utilisateur
@immutable
class UserPaymentSummary {
  final PaymentStatistics asPassengerStats;
  final List<PaymentItem> asPassengerBookings;
  final PaymentStatistics asDriverStats;
  final List<PaymentItem> asDriverBookings;

  const UserPaymentSummary({
    required this.asPassengerStats,
    required this.asPassengerBookings,
    required this.asDriverStats,
    required this.asDriverBookings,
  });

  factory UserPaymentSummary.fromJson(Map<String, dynamic> json) {
    final asPassenger = json['asPassenger'] ?? {};
    final asDriver = json['asDriver'] ?? {};

    return UserPaymentSummary(
      asPassengerStats: PaymentStatistics.fromJson(asPassenger['statistics'] ?? {}),
      asPassengerBookings: (asPassenger['bookings'] as List?)
          ?.map((b) => PaymentItem.fromJson(b))
          .toList() ?? [],
      asDriverStats: PaymentStatistics.fromJson(asDriver['statistics'] ?? {}),
      asDriverBookings: (asDriver['bookings'] as List?)
          ?.map((b) => PaymentItem.fromJson(b))
          .toList() ?? [],
    );
  }

  double get totalToReceive => asDriverStats.totalToPay;
  double get totalToPay => asPassengerStats.totalToPay;
  double get totalReceived => asDriverStats.totalPaid;
  double get totalPaid => asPassengerStats.totalPaid;
}
