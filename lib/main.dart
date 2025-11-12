// lib/main.dart

import 'package:co_trajet/utils/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

// Models
import 'models/trip.dart';

// Providers
import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/trip_provider.dart';
import 'providers/review_provider.dart';
import 'providers/message_provider.dart';
import 'providers/payment_provider.dart';

// Screens
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/driver_requests_screen.dart';
import 'screens/admin/users_management_screen.dart';
import 'screens/admin/statistics_screen.dart';
import 'screens/admin/trips_management_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/user/become_driver_screen.dart';
import 'screens/user/my_bookings_screen.dart';
import 'screens/user/profile_screen.dart';
import 'screens/user/dashboard_screen.dart';
import 'screens/user/payment_summary_screen.dart';
import 'screens/trips/create_trip_screen.dart';
import 'screens/trips/trip_details_screen.dart';
import 'screens/messages/conversations_screen.dart';
import 'screens/driver/driver_bookings_screen.dart';

void main() {
  // Indispensable pour que le formatage des dates en 'fr_FR' fonctionne.
  initializeDateFormatting('fr_FR', null).then((_) {
    runApp(const MyApp());
  });
}

/// Clé globale pour accéder au contexte du navigateur de n'importe où.
/// Utile pour la gestion de l'expiration de session dans ApiService.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // CORRECTION : La configuration des providers est simplifiée et complète.
    return MultiProvider(
      providers: [
        // AuthProvider est créé en premier et tente de se connecter automatiquement.
        ChangeNotifierProvider(create: (_) => AuthProvider()..tryAutoLogin()),
        // Les autres providers sont indépendants et créés simplement.
        ChangeNotifierProvider(create: (_) => TripProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
        ChangeNotifierProvider(create: (_) => MessageProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
      ],
      // Le Consumer écoute l'état de l'authentification pour afficher le bon écran au démarrage.
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return MaterialApp(
            title: 'Co-Trajet',
            theme: AppTheme.lightTheme,
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,

            // CORRECTION MAJEURE : La logique de l'AuthWrapper est maintenant ici.
            // Elle détermine l'écran d'accueil en fonction de l'état de connexion.
            home: !auth.isAutoLoginAttempted
                ? const SplashScreen() // Affiche un écran de chargement pendant la tentative d'auto-login.
                : auth.isAuthenticated
                    ? (auth.user?.isAdmin ?? false
                        ? const AdminDashboardScreen()
                        : const HomeScreen())
                    : const LoginScreen(),

            // CORRECTION : Toutes les routes de l'application sont maintenant définies.
            routes: {
              '/home': (ctx) => const HomeScreen(),
              '/driver-bookings': (ctx) => const DriverBookingsScreen(),
              '/login': (ctx) => const LoginScreen(),
              '/register': (ctx) => const RegisterScreen(),
              '/profile': (ctx) => const ProfileScreen(),
              '/my-bookings': (ctx) => const MyBookingsScreen(),
              '/create-trip': (ctx) => const CreateTripScreen(),
              '/become-driver': (ctx) => const BecomeDriverScreen(),
              '/admin': (ctx) => const AdminDashboardScreen(),
              '/admin/requests': (ctx) => DriverRequestsScreen(),
              '/admin/users': (ctx) => const UsersManagementScreen(),
              '/admin/statistics': (ctx) => const StatisticsScreen(),
              '/admin/trips': (ctx) => const TripsManagementScreen(),
              '/dashboard': (ctx) => const DashboardScreen(),
              '/payment-summary': (ctx) => const PaymentSummaryScreen(),
              '/conversations': (ctx) => const ConversationsScreen(),
              // Gère le passage d'arguments pour l'écran de détails du trajet.
              '/trip-details': (ctx) {
                final trip = ModalRoute.of(ctx)!.settings.arguments as Trip;
                return TripDetailsScreen(trip: trip);
              },
            },
          );
        },
      ),
    );
  }
}

/// Un simple écran de chargement affiché pendant que l'application
/// vérifie si un utilisateur est déjà connecté.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.directions_car,
                size: 80,
                color: Colors.white,
              ),
              const SizedBox(height: 24),
              Text(
                'Co-Trajet',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Voyagez ensemble, économisez ensemble',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// SUPPRIMÉ : Le widget AuthWrapper est maintenant intégré dans la logique du MaterialApp.