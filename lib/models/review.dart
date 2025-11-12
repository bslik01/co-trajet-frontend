// lib/models/review.dart

import 'package:flutter/foundation.dart';

/// Représente un utilisateur de manière simplifiée pour les avis
@immutable
class ReviewUser {
  final String id;
  final String nom;

  const ReviewUser({
    required this.id,
    required this.nom,
  });

  factory ReviewUser.fromJson(Map<String, dynamic> json) {
    return ReviewUser(
      id: json['_id'] ?? '',
      nom: json['nom'] ?? 'Utilisateur',
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'nom': nom,
  };
}

/// Représente un avis laissé par un utilisateur
@immutable
class Review {
  final String id;
  final ReviewUser author;
  final ReviewUser recipient;
  final String tripId;
  final int rating; // 1-5
  final String? comment;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Review({
    required this.id,
    required this.author,
    required this.recipient,
    required this.tripId,
    required this.rating,
    this.comment,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['_id'] ?? '',
      author: ReviewUser.fromJson(json['author']),
      recipient: ReviewUser.fromJson(json['recipient']),
      tripId: json['trip'] is String ? json['trip'] : json['trip']['_id'],
      rating: json['rating'] ?? 0,
      comment: json['comment'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'author': author.id,
    'recipient': recipient.id,
    'trip': tripId,
    'rating': rating,
    if (comment != null) 'comment': comment,
  };

  // Helper pour créer une requête de création d'avis
  Map<String, dynamic> toJsonForCreation() => {
    'tripId': tripId,
    'recipientId': recipient.id,
    'rating': rating,
    if (comment != null && comment!.isNotEmpty) 'comment': comment,
  };
}

/// Représente les statistiques d'avis d'un utilisateur
@immutable
class UserReviewStats {
  final List<Review> reviews;
  final double averageRating;
  final int totalReviews;

  const UserReviewStats({
    required this.reviews,
    required this.averageRating,
    required this.totalReviews,
  });

  factory UserReviewStats.fromJson(Map<String, dynamic> json) {
    final reviewsList = (json['reviews'] as List?)
        ?.map((r) => Review.fromJson(r))
        .toList() ?? [];

    return UserReviewStats(
      reviews: reviewsList,
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,
      totalReviews: json['totalReviews'] ?? 0,
    );
  }
}
