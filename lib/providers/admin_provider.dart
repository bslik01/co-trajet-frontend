// lib/providers/admin_provider.dart

import 'dart:developer';
import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AdminProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  // Demandes chauffeur
  List<User> _requests = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Statistiques
  Map<String, dynamic>? _statistics;
  bool _isLoadingStats = false;

  // Getters
  List<User> get requests => _requests;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get statistics => _statistics;
  bool get isLoadingStats => _isLoadingStats;

  // Statistiques calculées
  int get totalRequests => _requests.length;
  int get pendingRequests => _requests.where((r) => r.chauffeurProfile?.requestStatus == 'pending').length;
  int get needsRevisionRequests => _requests.where((r) => r.chauffeurProfile?.requestStatus == 'needs_revision').length;

  Future<void> fetchChauffeurRequests() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // CORRECTION : On attend bien une Map de la part de l'API.
      final Map<String, dynamic> responseData = await _apiService.getChauffeurRequests();
      
      // On extrait la liste de la clé "requests".
      final List<dynamic> requestsList = responseData['requests'];
      
      // On peut maintenant mapper la liste pour créer nos objets User.
      _requests = requestsList.map((data) => User.fromJson(data)).toList();

    } catch (e) {
      log('Erreur dans fetchChauffeurRequests: $e');
      _errorMessage = "Impossible de charger les demandes.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<User?> reviewDocument({
    required String userId,
    required String documentPath,
    required String status,
    String? reason,
  }) async {
    _errorMessage = null;
    try {
      final Map<String, dynamic> response = await _apiService.reviewDocument(
        userId, documentPath, status, reason
      );
      
      final updatedUser = User.fromJson(response['user']);
      
      final index = _requests.indexWhere((user) => user.id == userId);
      if (index != -1) {
        _requests[index] = updatedUser;
        notifyListeners();
      }
      
      return updatedUser;
    } catch (e) {
      log('Erreur dans reviewDocument: $e');
      _errorMessage = "Erreur lors de la mise à jour du document.";
      notifyListeners();
      return null;
    }
  }

  Future<bool> activateChauffeurProfile(String userId) async {
    _errorMessage = null;
    try {
      await _apiService.activateChauffeurProfile(userId);
      _requests.removeWhere((user) => user.id == userId);
      notifyListeners();
      return true;
    } catch (e) {
      log('Erreur dans activateChauffeurProfile: $e');
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Récupérer les statistiques globales
  Future<void> fetchStatistics() async {
    _isLoadingStats = true;
    notifyListeners();

    try {
      // Pour l'instant, on calcule les stats localement
      // TODO: Créer un endpoint backend pour les stats globales
      _statistics = {
        'totalUsers': 0, // À implémenter côté backend
        'totalTrips': 0, // À implémenter côté backend
        'totalBookings': 0, // À implémenter côté backend
        'totalDrivers': 0, // À implémenter côté backend
        'pendingRequests': pendingRequests,
        'needsRevisionRequests': needsRevisionRequests,
      };
    } catch (e) {
      log('Erreur dans fetchStatistics: $e');
    } finally {
      _isLoadingStats = false;
      notifyListeners();
    }
  }

  // Filtrer les demandes par statut
  List<User> getRequestsByStatus(String status) {
    return _requests.where((r) => r.chauffeurProfile?.requestStatus == status).toList();
  }

  // Rechercher une demande par nom ou email
  List<User> searchRequests(String query) {
    if (query.isEmpty) return _requests;
    final lowerQuery = query.toLowerCase();
    return _requests.where((r) {
      return r.nom.toLowerCase().contains(lowerQuery) ||
             r.email.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // Réinitialiser les données
  void clearData() {
    _requests.clear();
    _statistics = null;
    _errorMessage = null;
    notifyListeners();
  }
}