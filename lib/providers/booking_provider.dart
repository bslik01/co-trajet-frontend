// lib/providers/booking_provider.dart
import 'dart:developer';
import 'package:flutter/foundation.dart';
import '../models/booking.dart';
import '../services/api_service.dart';

class BookingProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  // --- État interne ---
  List<Booking> _userBookings = [];
  bool _isLoading = false;
  String? _errorMessage;

  // --- Getters publics ---
  List<Booking> get userBookings => _userBookings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // =========================================================
  // 🔁 Chargement des réservations de l'utilisateur connecté
  // =========================================================
  Future<void> fetchUserBookings() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final responseData = await _apiService.getMyBookings();
      final List<dynamic> bookingsList = responseData['bookings'] ?? [];

      _userBookings =
          bookingsList.map((data) => Booking.fromJson(data)).toList();
    } catch (e) {
      log('Erreur dans fetchUserBookings: $e');
      _errorMessage = "Impossible de charger vos réservations.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // =========================================================
  // 🧳 Demander une réservation (point de vue du passager)
  // =========================================================
  Future<bool> requestBooking({
    required String tripId,
    required int seatsBooked,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final responseData =
          await _apiService.requestBooking(tripId: tripId, seatsBooked: seatsBooked);

      final newBooking = Booking.fromJson(responseData['booking']);
      _userBookings.insert(0, newBooking); // Ajout immédiat en haut de la liste

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      log('Erreur dans requestBooking: $e');
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // =========================================================
  // ✅ Accepter une réservation (point de vue du conducteur)
  // =========================================================
  Future<Booking?> acceptBooking(String bookingId) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final responseData = await _apiService.acceptBooking(bookingId);
      final updatedBooking = Booking.fromJson(responseData['booking']);

      // Met à jour localement la réservation correspondante si elle existe
      final index = _userBookings.indexWhere((b) => b.id == bookingId);
      if (index != -1) {
        _userBookings[index] = updatedBooking;
        notifyListeners();
      }

      return updatedBooking;
    } catch (e) {
      log('Erreur dans acceptBooking: $e');
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // =========================================================
  // ❌ Refuser une réservation (point de vue du conducteur)
  // =========================================================
  Future<Booking?> refuseBooking(String bookingId) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final responseData = await _apiService.refuseBooking(bookingId);
      final updatedBooking = Booking.fromJson(responseData['booking']);

      // Met à jour localement la réservation correspondante
      final index = _userBookings.indexWhere((b) => b.id == bookingId);
      if (index != -1) {
        _userBookings[index] = updatedBooking;
        notifyListeners();
      }

      return updatedBooking;
    } catch (e) {
      log('Erreur dans refuseBooking: $e');
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // =========================================================
  // 🚫 Annuler une réservation (point de vue du passager)
  // =========================================================
  Future<bool> cancelBooking(String bookingId) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final responseData = await _apiService.cancelBooking(bookingId);
      final updatedBooking = Booking.fromJson(responseData['booking']);

      // Met à jour localement la réservation correspondante
      final index = _userBookings.indexWhere((b) => b.id == bookingId);
      if (index != -1) {
        _userBookings[index] = updatedBooking;
        notifyListeners();
      }

      return true;
    } catch (e) {
      log('Erreur dans cancelBooking: $e');
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // =========================================================
  // 📋 Récupérer les réservations d'un trajet (conducteur)
  // =========================================================
  Future<List<Booking>> getTripBookings(String tripId) async {
    try {
      final responseData = await _apiService.getTripBookings(tripId);
      final List<dynamic> bookingsList = responseData['bookings'] ?? [];
      
      return bookingsList.map((data) => Booking.fromJson(data)).toList();
    } catch (e) {
      log('Erreur dans getTripBookings: $e');
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  // =========================================================
  // 🔄 Rafraîchir manuellement les réservations
  // =========================================================
  Future<void> refreshBookings() async {
    await fetchUserBookings();
  }

  // =========================================================
  // 🧹 Nettoyage lors du logout
  // =========================================================
  void clearBookings() {
    _userBookings.clear();
    _errorMessage = null;
    notifyListeners();
  }
}
