// lib/services/api_service.dart
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import '../main.dart'; // Pour navigatorKey
import '../providers/auth_provider.dart';
import '../utils/constants.dart'; // baseUrl

class ApiService {
  late Dio _dio;
  String? _token;

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  ApiService._internal() {
    _dio = Dio(BaseOptions(baseUrl: Constants.baseUrl));

    // --- Intercepteurs pour ajouter le token et gérer 401 ---
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_token != null && _token!.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $_token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        if (e.response?.statusCode == 401) {
          log("ApiService: Erreur 401 détectée. Déconnexion automatique...");
          final context = navigatorKey.currentContext;
          if (context != null) {
            Provider.of<AuthProvider>(context, listen: false).logout();
          }
        }
        return handler.next(e);
      },
    ));
  }

  // --- Gestion du token ---
  void setToken(String? token) {
    _token = token;
  }

  // --- Gestion des erreurs Dio ---
  Exception _handleDioError(DioException e) {
    String errorMessage;
    
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        errorMessage = "Délai d'attente dépassé. Vérifiez votre connexion internet.";
        break;
        
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 400) {
          // Erreur de validation
          if (e.response?.data is Map<String, dynamic>) {
            final responseData = e.response!.data as Map<String, dynamic>;
            errorMessage = responseData['message'] ?? 'Données invalides.';
          } else {
            errorMessage = 'Données invalides.';
          }
        } else if (statusCode == 401) {
          errorMessage = "Session expirée. Veuillez vous reconnecter.";
        } else if (statusCode == 403) {
          errorMessage = "Accès refusé. Vous n'avez pas les permissions nécessaires.";
        } else if (statusCode == 404) {
          errorMessage = "Ressource non trouvée.";
        } else if (statusCode == 500) {
          errorMessage = "Erreur serveur. Veuillez réessayer plus tard.";
        } else {
          // Essayer d'extraire le message du serveur
          if (e.response?.data is Map<String, dynamic>) {
            final responseData = e.response!.data as Map<String, dynamic>;
            errorMessage = responseData['message'] ?? 'Erreur serveur (${statusCode ?? 'inconnu'}).';
          } else if (e.response?.data is String) {
            errorMessage = e.response!.data;
          } else {
            errorMessage = 'Erreur serveur (${statusCode ?? 'inconnu'}).';
          }
        }
        break;
        
      case DioExceptionType.cancel:
        errorMessage = "Requête annulée.";
        break;
        
      case DioExceptionType.connectionError:
        errorMessage = "Impossible de se connecter au serveur. Vérifiez votre connexion internet.";
        break;
        
      default:
        errorMessage = "Une erreur inattendue est survenue.";
    }
    
    log('ApiService Erreur [${e.type}]: $errorMessage');
    return Exception(errorMessage);
  }

  // =========================================================
  // 🧑‍💻 AUTHENTIFICATION
  // =========================================================
  Future<Map<String, dynamic>> register({
    required String nom,
    required String email,
    required String motDePasse,
  }) async {
    try {
      final response = await _dio.post('/api/auth/register', data: {
        'nom': nom,
        'email': email,
        'motDePasse': motDePasse,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String motDePasse,
  }) async {
    try {
      final response = await _dio.post('/api/auth/login', data: {
        'email': email,
        'motDePasse': motDePasse,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // =========================================================
  // 👤 UTILISATEUR
  // =========================================================
  Future<Map<String, dynamic>> getMe() async {
    try {
      final response = await _dio.get('/api/users/me');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> submitDriverRequest(
      Map<String, dynamic> requestData) async {
    try {
      final response =
          await _dio.post('/api/users/become-chauffeur', data: requestData);
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getMyBookings() async {
    try {
      final response = await _dio.get('/api/users/me/bookings');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getMyTrips() async {
    try {
      final response = await _dio.get('/api/users/me/trips');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // =========================================================
  // 🚗 TRAJETS
  // =========================================================
  Future<Map<String, dynamic>> getTrips({
    String? villeDepart,
    String? villeArrivee,
    DateTime? dateDepart,
  }) async {
    try {
      final response = await _dio.get('/api/trips', queryParameters: {
        if (villeDepart != null) 'villeDepart': villeDepart,
        if (villeArrivee != null) 'villeArrivee': villeArrivee,
        if (dateDepart != null) 'dateDepart': dateDepart.toIso8601String(),
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> createTrip({
    required String villeDepart,
    required String villeArrivee,
    required DateTime dateDepart,
    required int placesDisponibles,
    required double prix,
  }) async {
    try {
      final response = await _dio.post('/api/trips', data: {
        'villeDepart': villeDepart,
        'villeArrivee': villeArrivee,
        'dateDepart': dateDepart.toIso8601String(),
        'placesDisponibles': placesDisponibles,
        'prix': prix,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteTrip(String tripId) async {
    try {
      await _dio.delete('/api/trips/$tripId');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getMyTripsWithBookings() async {
    try {
      final response = await _dio.get('/api/trips/my-trips');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // =========================================================
  // 🧾 RÉSERVATIONS
  // =========================================================
  Future<Map<String, dynamic>> requestBooking({
    required String tripId,
    required int seatsBooked,
  }) async {
    try {
      final response = await _dio.post('/api/trips/$tripId/book', data: {
        'seatsBooked': seatsBooked,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> acceptBooking(String bookingId) async {
    try {
      final response = await _dio.patch('/api/bookings/$bookingId/accept');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> refuseBooking(String bookingId) async {
    try {
      final response = await _dio.patch('/api/bookings/$bookingId/refuse');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // =========================================================
  // ☁️ UPLOADS / ADMIN (facultatif si implémenté plus tard)
  // =========================================================
  Future<Map<String, dynamic>> generateCloudinarySignature() async {
    try {
      final response = await _dio.post('/api/uploads/generate-signature');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // --- ADMINISTRATION FUTURE ---
  Future<Map<String, dynamic>> getChauffeurRequests() async {
    try {
      final response = await _dio.get('/api/admin/chauffeur-requests');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> reviewDocument(
      String userId, String documentPath, String status, String? reason) async {
    try {
      final response =
          await _dio.put('/api/admin/chauffeur-requests/$userId/documents',
              data: {
            'documentPath': documentPath,
            'status': status,
            if (reason != null) 'reason': reason,
          });
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> activateChauffeurProfile(String userId) async {
    try {
      final response =
          await _dio.put('/api/admin/chauffeur-requests/$userId/activate');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // =========================================================
  // 📊 TABLEAU DE BORD
  // =========================================================
  Future<Map<String, dynamic>> getMyReservations() async {
    try {
      final response = await _dio.get('/api/users/me/reservations');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getMyPublishedTrips() async {
    try {
      final response = await _dio.get('/api/users/me/trajets-publies');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getMyHistory() async {
    try {
      final response = await _dio.get('/api/users/me/historique');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // =========================================================
  // 📝 RÉSERVATIONS (ACTIONS)
  // =========================================================
  Future<Map<String, dynamic>> cancelBooking(String bookingId) async {
    try {
      final response = await _dio.patch('/api/bookings/$bookingId/cancel');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getTripBookings(String tripId) async {
    try {
      final response = await _dio.get('/api/bookings/trip/$tripId');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // =========================================================
  // ⭐ AVIS
  // =========================================================
  Future<Map<String, dynamic>> createReview({
    required String tripId,
    required String recipientId,
    required int rating,
    String? comment,
  }) async {
    try {
      final response = await _dio.post('/api/reviews', data: {
        'tripId': tripId,
        'recipientId': recipientId,
        'rating': rating,
        if (comment != null && comment.isNotEmpty) 'comment': comment,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getUserReviews(String userId) async {
    try {
      final response = await _dio.get('/api/reviews/user/$userId');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getReviewsByUser(String userId) async {
    try {
      final response = await _dio.get('/api/reviews/by-user/$userId');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // =========================================================
  // 💬 MESSAGERIE
  // =========================================================
  Future<Map<String, dynamic>> getUserConversations() async {
    try {
      final response = await _dio.get('/api/conversations');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getOrCreateConversation({
    required String tripId,
    String? passengerId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/conversations/trip/$tripId',
        queryParameters: passengerId != null ? {'passengerId': passengerId} : null,
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getMessages(String conversationId) async {
    try {
      final response = await _dio.get('/api/conversations/$conversationId/messages');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> sendMessage({
    required String conversationId,
    required String content,
  }) async {
    try {
      final response = await _dio.post(
        '/api/conversations/$conversationId/messages',
        data: {'content': content},
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // =========================================================
  // 💰 PAIEMENTS
  // =========================================================
  Future<Map<String, dynamic>> getUserPaymentSummary() async {
    try {
      final response = await _dio.get('/api/users/me/payment-summary');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getBookingPaymentSummary(String bookingId) async {
    try {
      final response = await _dio.get('/api/bookings/$bookingId/payment-summary');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> markBookingAsPaid(String bookingId) async {
    try {
      final response = await _dio.patch('/api/bookings/$bookingId/mark-paid');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getTripPaymentStatus(String tripId) async {
    try {
      final response = await _dio.get('/api/bookings/trip/$tripId/payment-status');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // =========================================================
  // 🚗 TRAJETS (ACTIONS SUPPLÉMENTAIRES)
  // =========================================================
  Future<Map<String, dynamic>> markTripAsCompleted(String tripId) async {
    try {
      final response = await _dio.patch('/api/trips/$tripId/complete');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }
}
