// lib/providers/message_provider.dart

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/conversation.dart';
import '../models/message.dart';
import '../services/api_service.dart';

class MessageProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Conversation> _conversations = [];
  Conversation? _currentConversation;
  List<Message> _messages = [];
  bool _isLoading = false;
  String? _errorMessage;
  Timer? _pollingTimer;

  // Getters
  List<Conversation> get conversations => _conversations;
  Conversation? get currentConversation => _currentConversation;
  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Récupérer toutes les conversations de l'utilisateur
  Future<void> fetchConversations() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.getUserConversations();
      _conversations = (response['conversations'] as List)
          .map((c) => Conversation.fromJson(c))
          .toList();
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Obtenir ou créer une conversation pour un trajet
  Future<bool> getOrCreateConversation(String tripId, {String? passengerId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.getOrCreateConversation(
        tripId: tripId,
        passengerId: passengerId,
      );
      _currentConversation = Conversation.fromJson(response['conversation']);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Récupérer les messages d'une conversation
  Future<void> fetchMessages(String conversationId) async {
    try {
      final response = await _apiService.getMessages(conversationId);
      _messages = (response['messages'] as List)
          .map((m) => Message.fromJson(m))
          .toList();
      
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Envoyer un message
  Future<bool> sendMessage(String conversationId, String content) async {
    try {
      final response = await _apiService.sendMessage(
        conversationId: conversationId,
        content: content,
      );
      
      final newMessage = Message.fromJson(response['messageData']);
      _messages.add(newMessage);
      
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Démarrer le polling pour les nouveaux messages
  void startPolling(String conversationId, {int intervalSeconds = 15}) {
    stopPolling(); // Arrêter le polling existant
    
    _pollingTimer = Timer.periodic(
      Duration(seconds: intervalSeconds),
      (_) => fetchMessages(conversationId),
    );
  }

  /// Arrêter le polling
  void stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  /// Nettoyer les données
  void clear() {
    stopPolling();
    _conversations = [];
    _currentConversation = null;
    _messages = [];
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }
}
