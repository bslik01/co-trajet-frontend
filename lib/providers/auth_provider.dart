// lib/providers/auth_provider.dart

import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import '../services/api_service.dart';
// SUPPRIMÉ : L'import vers un écran est une mauvaise pratique.

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  User? _user;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isAutoLoginAttempted = false; // Pour s'assurer que l'auto-login ne tourne qu'une fois.

  // --- Getters ---
  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _token != null && _user != null;
  bool get isAutoLoginAttempted => _isAutoLoginAttempted;

  // --- Méthodes privées de gestion d'état ---
  void _startLoading() {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
  }

  void _stopLoading({String? error}) {
    _isLoading = false;
    _errorMessage = error;
    notifyListeners();
  }

  /// Méthode centrale pour mettre à jour l'état d'authentification.
  Future<void> _updateAuthState(String token, Map<String, dynamic> userData) async {
    _token = token;
    _user = User.fromJson(userData);
    _apiService.setToken(_token);
    await _storage.write(key: 'jwt_token', value: _token);
    notifyListeners();
  }

  // --- Actions Publiques ---

  Future<bool> login(String email, String password) async {
    _startLoading();
    try {
      final response = await _apiService.login(email: email, motDePasse: password);
      await _updateAuthState(response['accessToken'], response['user']);
      _stopLoading();
      return true;
    } catch (e) {
      _stopLoading(error: e.toString());
      return false;
    }
  }

  Future<bool> register({required String nom, required String email, required String motDePasse}) async {
    _startLoading();
    try {
      final response = await _apiService.register(nom: nom, email: email, motDePasse: motDePasse);
      await _updateAuthState(response['accessToken'], response['user']);
      _stopLoading();
      return true;
    } catch (e) {
      _stopLoading(error: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    _user = null;
    _token = null;
    _apiService.setToken(null);
    await _storage.delete(key: 'jwt_token');
    notifyListeners();
  }

  /// Tente de connecter l'utilisateur automatiquement au démarrage de l'app.
  Future<void> tryAutoLogin() async {
    if (_isAutoLoginAttempted) return;

    final token = await _storage.read(key: 'jwt_token');
    if (token == null || token.isEmpty) {
      _isAutoLoginAttempted = true;
      notifyListeners();
      return;
    }

    _token = token;
    _apiService.setToken(_token);

    // AMÉLIORATION MAJEURE : On récupère les données de l'utilisateur.
    // C'est essentiel pour que l'app connaisse l'utilisateur au redémarrage.
    try {
      await fetchUserDetails();
    } catch (e) {
      // Si le token est expiré ou invalide, on déconnecte.
      log("Auto-login a échoué (token invalide ?): $e");
      await logout();
    } finally {
      _isAutoLoginAttempted = true;
      notifyListeners();
    }
  }

  /// Récupère les détails de l'utilisateur connecté via la route /users/me.
  Future<void> fetchUserDetails() async {
    try {
      final response = await _apiService.getMe();
      _user = User.fromJson(response['user']);
      notifyListeners();
    } catch (e) {
      log("Erreur dans fetchUserDetails: $e");
      // Propage l'erreur pour que tryAutoLogin puisse la gérer.
      throw Exception("Impossible de récupérer les détails de l'utilisateur.");
    }
  }
  
  /// CORRIGÉ : Soumet une demande chauffeur en utilisant un Map et non un objet inconnu.
  Future<bool> submitDriverRequest(Map<String, dynamic> requestData) async {
    _startLoading();
    try {
      final response = await _apiService.submitDriverRequest(requestData);

      // Met à jour l'utilisateur local avec les nouvelles données du profil.
      if (response['user'] != null) {
          _user = User.fromJson(response['user']);
      }
      _stopLoading();
      return true;
    } catch (e) {
      _stopLoading(error: e.toString());
      return false;
    }
  }
}