// lib/providers/review_provider.dart

import 'package:flutter/foundation.dart';
import '../models/review.dart';
import '../services/api_service.dart';

class ReviewProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Review> _userReviews = [];
  UserReviewStats? _userReviewStats;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<Review> get userReviews => _userReviews;
  UserReviewStats? get userReviewStats => _userReviewStats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Créer un avis
  Future<bool> createReview({
    required String tripId,
    required String recipientId,
    required int rating,
    String? comment,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.createReview(
        tripId: tripId,
        recipientId: recipientId,
        rating: rating,
        comment: comment,
      );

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

  /// Récupérer les avis d'un utilisateur
  Future<void> fetchUserReviews(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.getUserReviews(userId);
      _userReviewStats = UserReviewStats.fromJson(response);
      _userReviews = _userReviewStats!.reviews;
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Récupérer les avis laissés par un utilisateur
  Future<void> fetchReviewsByUser(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.getReviewsByUser(userId);
      _userReviews = (response['reviews'] as List)
          .map((r) => Review.fromJson(r))
          .toList();
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Nettoyer les données
  void clear() {
    _userReviews = [];
    _userReviewStats = null;
    _errorMessage = null;
    notifyListeners();
  }
}
