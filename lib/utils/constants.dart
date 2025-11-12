// lib/utils/constants.dart
import 'dart:io';

class Constants {
  // URL de base de l'API (adapté pour Android et iOS)
  static final String baseUrl = Platform.isAndroid 
      ? 'http://10.0.2.2:5000' 
      : 'http://localhost:5000';
  
  // ========== ENDPOINTS AUTH ==========
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  
  // ========== ENDPOINTS TRIPS ==========
  static const String tripsEndpoint = '/trips';
  
  // ========== ENDPOINTS USERS ==========
  static const String userMeEndpoint = '/users/me';
  static const String userReservationsEndpoint = '/users/me/reservations';
  static const String userPublishedTripsEndpoint = '/users/me/trajets-publies';
  static const String userHistoryEndpoint = '/users/me/historique';
  static const String userPaymentSummaryEndpoint = '/users/me/payment-summary';
  static const String becomeDriverEndpoint = '/users/become-chauffeur';
  static const String userBookingsEndpoint = '/users/me/bookings';
  static const String userTripsEndpoint = '/users/me/trips';
  
  // ========== ENDPOINTS BOOKINGS ==========
  static const String bookingsEndpoint = '/bookings';
  
  // ========== ENDPOINTS REVIEWS ==========
  static const String reviewsEndpoint = '/reviews';
  
  // ========== ENDPOINTS CONVERSATIONS ==========
  static const String conversationsEndpoint = '/conversations';
  
  // ========== ENDPOINTS ADMIN ==========
  static const String adminChauffeurRequestsEndpoint = '/admin/chauffeur-requests';
  
  // ========== ENDPOINTS UPLOAD ==========
  static const String generateSignatureEndpoint = '/uploads/generate-signature';
  
  // ========== CLÉS DE STOCKAGE ==========
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  
  // ========== STATUTS DE RÉSERVATION ==========
  static const String statusEnAttente = 'en_attente';
  static const String statusConfirmee = 'confirmee';
  static const String statusRefusee = 'refusee';
  static const String statusAnnuleePassager = 'annulee_passager';
  static const String statusAnnuleeConducteur = 'annulee_conducteur';
  
  // ========== STATUTS DE PAIEMENT ==========
  static const String paymentStatusNonPaye = 'non_paye';
  static const String paymentStatusPaye = 'paye';
  
  // ========== MÉTHODES DE PAIEMENT ==========
  static const String paymentMethodEspeces = 'especes';
  static const String paymentMethodMobileMoney = 'mobile_money';
  
  // ========== STATUTS DE TRAJET ==========
  static const String tripStatusUpcoming = 'upcoming';
  static const String tripStatusCompleted = 'completed';
  static const String tripStatusCancelled = 'cancelled';
  
  // ========== RÔLES UTILISATEUR ==========
  static const String rolePassager = 'passager';
  static const String roleChauffeur = 'chauffeur';
  static const String roleAdmin = 'admin';
  
  // ========== STATUTS DE DEMANDE CHAUFFEUR ==========
  static const String requestStatusNone = 'none';
  static const String requestStatusPending = 'pending';
  static const String requestStatusNeedsRevision = 'needs_revision';
  static const String requestStatusApproved = 'approved';
  static const String requestStatusRejected = 'rejected';
  
  // ========== STATUTS DE DOCUMENT ==========
  static const String docStatusNotSubmitted = 'not_submitted';
  static const String docStatusPending = 'pending';
  static const String docStatusApproved = 'approved';
  static const String docStatusRejected = 'rejected';
}
