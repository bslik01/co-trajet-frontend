// lib/models/message.dart

import 'package:flutter/foundation.dart';

/// Représente l'expéditeur d'un message
@immutable
class MessageSender {
  final String id;
  final String nom;

  const MessageSender({
    required this.id,
    required this.nom,
  });

  factory MessageSender.fromJson(Map<String, dynamic> json) {
    return MessageSender(
      id: json['_id'] ?? '',
      nom: json['nom'] ?? 'Utilisateur',
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'nom': nom,
  };
}

/// Représente un message dans une conversation
@immutable
class Message {
  final String id;
  final String conversationId;
  final MessageSender sender;
  final String content;
  final bool isRead;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Message({
    required this.id,
    required this.conversationId,
    required this.sender,
    required this.content,
    this.isRead = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['_id'] ?? '',
      conversationId: json['conversation'] ?? '',
      sender: MessageSender.fromJson(json['sender']),
      content: json['content'] ?? '',
      isRead: json['isRead'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'conversation': conversationId,
    'sender': sender.toJson(),
    'content': content,
    'isRead': isRead,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  // Helper pour créer une requête d'envoi de message
  Map<String, dynamic> toJsonForSending() => {
    'content': content,
  };

  // Helper pour vérifier si le message est de l'utilisateur actuel
  bool isFromUser(String userId) => sender.id == userId;
}
