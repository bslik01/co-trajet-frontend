// lib/providers/trip_provider.dart
import 'package:flutter/material.dart';
import '../models/mytrip.dart';
import '../models/trip.dart';
import '../services/api_service.dart';
import 'auth_provider.dart';

class TripProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  bool _disposed = false;

  TripProvider(AuthProvider authProvider); // Keep constructor for DI, but remove unused field

  List<Trip> _trips = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Trip> get trips => _trips;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<MyTrip> _myTrips = [];
  List<MyTrip> get myTrips => _myTrips;

  // Nouvel état pour le détail du trajet
  Trip? _selectedTrip;
  bool _isDetailLoading = false;
  String? _detailErrorMessage;

  Trip? get selectedTrip => _selectedTrip;
  bool get isDetailLoading => _isDetailLoading;
  String? get detailErrorMessage => _detailErrorMessage;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }

  Future<void> fetchTrips() async {
    if (_disposed) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final List<dynamic> tripData = await _apiService.getTrips();
      if (_disposed) return;
      _trips = tripData.map((data) => Trip.fromJson(data)).toList();
    } catch (e) {
      if (_disposed) return;
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createTrip({
    required String villeDepart,
    required String villeArrivee,
    required String dateDepart,
    required int placesDisponibles,
    required double prix,
  }) async {
    if (_disposed) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.createTrip(
        villeDepart: villeDepart,
        villeArrivee: villeArrivee,
        dateDepart: dateDepart,
        placesDisponibles: placesDisponibles,
        prix: prix,
      );
      if (_disposed) return false;
      // Après une création réussie, rafraîchir la liste des trajets
      await fetchTrips();
      return true;
    } catch (e) {
      if (_disposed) return false;
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchMyTrips() async {
    if (_disposed) return;

    _isLoading = true;
    notifyListeners();

    try {
      final List<dynamic> tripData = await _apiService.getMyTrips();
      if (_disposed) return;
      _myTrips = tripData.map((data) => MyTrip.fromJson(data)).toList();
    } catch (e) {
      if (_disposed) return;
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchTripById(String tripId) async {
    _isDetailLoading = true;
    _detailErrorMessage = null;
    notifyListeners();

    try {
      final tripData = await _apiService.getTripById(tripId);
      _selectedTrip = Trip.fromJson(tripData);
    } catch (e) {
      _detailErrorMessage = e.toString();
    }

    _isDetailLoading = false;
    notifyListeners();
  }

  // Pour nettoyer l'état quand on quitte la page de détails
  void clearSelectedTrip() {
    _selectedTrip = null;
  }
}