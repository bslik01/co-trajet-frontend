// lib/models/conversation.dart

import 'package:flutter/foundation.dart';
import 'message.dart';

/// Représente un participant à une conversation
@immutable
class ConversationParticipant {
  final String id;
  final String nom;
  final String? email;

  const ConversationParticipant({
    required this.id,
    required this.nom,
    this.email,
  });

  factory ConversationParticipant.fromJson(Map<String, dynamic> json) {
    return ConversationParticipant(
      id: json['_id'] ?? '',
      nom: json['nom'] ?? 'Utilisateur',
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'nom': nom,
    if (email != null) 'email': email,
  };
}

/// Représente une conversation entre deux utilisateurs pour un trajet
@immutable
class Conversation {
  final String id;
  final String tripId;
  final List<ConversationParticipant> participants;
  final Message? lastMessage;
  final DateTime lastMessageAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Conversation({
    required this.id,
    required this.tripId,
    required this.participants,
    this.lastMessage,
    required this.lastMessageAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    final participantsList = (json['participants'] as List?)
        ?.map((p) => ConversationParticipant.fromJson(p))
        .toList() ?? [];

    return Conversation(
      id: json['_id'] ?? '',
      tripId: json['trip'] is String ? json['trip'] : json['trip']['_id'],
      participants: participantsList,
      lastMessage: json['lastMessage'] != null 
          ? Message.fromJson(json['lastMessage']) 
          : null,
      lastMessageAt: DateTime.parse(json['lastMessageAt']),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'trip': tripId,
    'participants': participants.map((p) => p.toJson()).toList(),
    if (lastMessage != null) 'lastMessage': lastMessage!.toJson(),
    'lastMessageAt': lastMessageAt.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  // Helper pour obtenir l'autre participant
  ConversationParticipant? getOtherParticipant(String currentUserId) {
    try {
      return participants.firstWhere((p) => p.id != currentUserId);
    } catch (e) {
      return null;
    }
  }
}
