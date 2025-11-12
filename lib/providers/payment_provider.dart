// lib/providers/payment_provider.dart

import 'package:flutter/foundation.dart';
import '../models/payment_summary.dart';
import '../services/api_service.dart';

class PaymentProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  UserPaymentSummary? _userPaymentSummary;
  BookingPaymentSummary? _bookingPaymentSummary;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  UserPaymentSummary? get userPaymentSummary => _userPaymentSummary;
  BookingPaymentSummary? get bookingPaymentSummary => _bookingPaymentSummary;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Récupérer le récapitulatif global des paiements
  Future<void> fetchUserPaymentSummary() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.getUserPaymentSummary();
      _userPaymentSummary = UserPaymentSummary.fromJson(response['summary']);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Récupérer le récapitulatif de paiement d'une réservation
  Future<void> fetchBookingPaymentSummary(String bookingId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.getBookingPaymentSummary(bookingId);
      _bookingPaymentSummary = BookingPaymentSummary.fromJson(response['paymentSummary']);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Marquer une réservation comme payée (conducteur)
  Future<bool> markBookingAsPaid(String bookingId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.markBookingAsPaid(bookingId);
      
      // Rafraîchir le récapitulatif
      await fetchUserPaymentSummary();
      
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

  /// Nettoyer les données
  void clear() {
    _userPaymentSummary = null;
    _bookingPaymentSummary = null;
    _errorMessage = null;
    notifyListeners();
  }
}
