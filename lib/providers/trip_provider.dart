// lib/providers/trip_provider.dart
import 'dart:developer';
import 'package:flutter/foundation.dart';
import '../models/trip.dart';
import '../services/api_service.dart';

class TripProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  // =========================================================
  // 🔍 Recherche de trajets
  // =========================================================
  List<Trip> _searchedTrips = [];
  bool _isLoading = false;
  String? _errorMessage;
   bool _isLoadingMyTrips = false; 

  // =========================================================
  // 🧑‍✈️ Trajets de l'utilisateur connecté (chauffeur)
  // =========================================================
  List<Trip> _myTrips = [];
  bool _isMyTripsLoading = false;
  String? _myTripsError;

  // =========================================================
  // 🚗 Trajets + réservations (chauffeur)
  // =========================================================
  List<Trip> _myTripsWithBookings = [];
  bool _isMyTripsWithBookingsLoading = false;
  String? _myTripsWithBookingsError;

  // =========================================================
  // --- Getters publics ---
  // =========================================================
  List<Trip> get searchedTrips => _searchedTrips;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Trip> get myTrips => _myTrips;
  bool get isMyTripsLoading => _isMyTripsLoading;
  String? get myTripsError => _myTripsError;

  List<Trip> get myTripsWithBookings => _myTripsWithBookings;
  bool get isMyTripsWithBookingsLoading => _isMyTripsWithBookingsLoading;
  String? get myTripsWithBookingsError => _myTripsWithBookingsError;

  // =========================================================
  // 🔍 Rechercher des trajets publics (passager)
  // Correspond à GET /api/trips?villeDepart=...&villeArrivee=...
  // =========================================================
  Future<void> searchTrips({
    String? villeDepart,
    String? villeArrivee,
    DateTime? dateDepart,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final responseData = await _apiService.getTrips(
        villeDepart: villeDepart,
        villeArrivee: villeArrivee,
        dateDepart: dateDepart,
      );

      final List<dynamic> tripsList = responseData['trips'] ?? [];
      _searchedTrips =
          tripsList.map((data) => Trip.fromJson(data)).toList();
    } catch (e) {
      log('Erreur dans searchTrips: $e');
      _errorMessage = 'Impossible de charger les trajets.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // =========================================================
  // 🧍‍♂️ Récupérer les trajets du chauffeur connecté
  // Correspond à GET /api/users/me/trips
  // =========================================================
  Future<void> fetchMyTrips() async {
    _isMyTripsLoading = true;
    _myTripsError = null;
    notifyListeners();

    try {
      final responseData = await _apiService.getMyTrips();
      final List<dynamic> tripsList = responseData['trips'] ?? [];
      _myTrips = tripsList.map((data) => Trip.fromJson(data)).toList();
    } catch (e) {
      log('Erreur dans fetchMyTrips: $e');
      _myTripsError = 'Impossible de charger vos trajets.';
    } finally {
      _isMyTripsLoading = false;
      notifyListeners();
    }
  }

  // =========================================================
  // 🧾 Récupérer les trajets du chauffeur avec les réservations associées
  // Correspond à GET /api/trips/my-trips
  // =========================================================
  Future<void> fetchMyTripsWithBookings() async {
    _isMyTripsWithBookingsLoading = true;
    _myTripsWithBookingsError = null;
    _isLoadingMyTrips = true; 
    notifyListeners();

    try {
      final responseData = await _apiService.getMyTripsWithBookings();
      final List<dynamic> tripsList = responseData['trips'] ?? [];

      _myTripsWithBookings =
          tripsList.map((data) => Trip.fromJson(data)).toList();
    } catch (e) {
      log('Erreur dans fetchMyTripsWithBookings: $e');
      _myTripsWithBookingsError =
          "Impossible de charger vos trajets et réservations.";
    } finally {
      _isMyTripsWithBookingsLoading = false;
       _isLoadingMyTrips = false;
      notifyListeners();
    }
  }

  // =========================================================
  // ✏️ Créer un nouveau trajet
  // Correspond à POST /api/trips
  // =========================================================
  Future<bool> createTrip({
    required String villeDepart,
    required String villeArrivee,
    required DateTime dateDepart,
    required int placesDisponibles,
    required double prix,
  }) async {
    _isMyTripsLoading = true;
    _myTripsError = null;
    notifyListeners();

    try {
      final responseData = await _apiService.createTrip(
        villeDepart: villeDepart,
        villeArrivee: villeArrivee,
        dateDepart: dateDepart,
        placesDisponibles: placesDisponibles,
        prix: prix,
      );

      final newTrip = Trip.fromJson(responseData['trip']);
      _myTrips.insert(0, newTrip); // Ajout rapide dans la liste

      _isMyTripsLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      log('Erreur dans createTrip: $e');
      _myTripsError = e.toString();
      _isMyTripsLoading = false;
      notifyListeners();
      return false;
    }
  }

  // =========================================================
  // 🗑️ Supprimer un trajet
  // Correspond à DELETE /api/trips/:id
  // =========================================================
  Future<bool> deleteTrip(String tripId) async {
    _isMyTripsLoading = true;
    _myTripsError = null;
    notifyListeners();

    try {
      await _apiService.deleteTrip(tripId);
      _myTrips.removeWhere((trip) => trip.id == tripId);
      _isMyTripsLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      log('Erreur dans deleteTrip: $e');
      _myTripsError = "Erreur lors de la suppression du trajet.";
      _isMyTripsLoading = false;
      notifyListeners();
      return false;
    }
  }

  // =========================================================
  // 🔄 Rafraîchir manuellement les trajets du chauffeur
  // =========================================================
  Future<void> refreshMyTrips() async {
    await fetchMyTrips();
  }

  // =========================================================
  // 🧹 Réinitialiser les données locales (par ex. au logout)
  // =========================================================
  void clearTrips() {
    _searchedTrips.clear();
    _myTrips.clear();
    _myTripsWithBookings.clear();
    _errorMessage = null;
    _myTripsError = null;
    _myTripsWithBookingsError = null;
    notifyListeners();
  }
  // =========================================================
  // 📊 Récupérer les réservations à venir (tableau de bord passager)
  // =========================================================
  Future<List<dynamic>> getMyReservations() async {
    try {
      final responseData = await _apiService.getMyReservations();
      return responseData['reservations'] ?? [];
    } catch (e) {
      log('Erreur dans getMyReservations: $e');
      return [];
    }
  }

  // =========================================================
  // 📊 Récupérer les trajets publiés à venir (tableau de bord conducteur)
  // =========================================================
  Future<List<Trip>> getMyPublishedTrips() async {
    try {
      final responseData = await _apiService.getMyPublishedTrips();
      final List<dynamic> tripsList = responseData['trips'] ?? [];
      return tripsList.map((data) => Trip.fromJson(data)).toList();
    } catch (e) {
      log('Erreur dans getMyPublishedTrips: $e');
      return [];
    }
  }

  // =========================================================
  // 📜 Récupérer l'historique des trajets
  // =========================================================
  Future<Map<String, dynamic>> getMyHistory() async {
    try {
      final responseData = await _apiService.getMyHistory();
      return responseData['history'] ?? {};
    } catch (e) {
      log('Erreur dans getMyHistory: $e');
      return {};
    }
  }

  // =========================================================
  // ✅ Marquer un trajet comme terminé (conducteur)
  // =========================================================
  Future<bool> markTripAsCompleted(String tripId) async {
    try {
      await _apiService.markTripAsCompleted(tripId);
      
      // Rafraîchir la liste des trajets
      await fetchMyTrips();
      
      return true;
    } catch (e) {
      log('Erreur dans markTripAsCompleted: $e');
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
