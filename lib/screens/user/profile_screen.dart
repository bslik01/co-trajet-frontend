// lib/screens/user/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/trip_provider.dart';
import '../../widgets/trip_booking_card.dart'; // IMPORTANT : On utilise le bon widget.

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Le chargement des données est géré directement dans les sections.
  @override
  void initState() {
    super.initState();
    // Charger les données initiales pour les deux sections.
    Future.microtask(() {
      context.read<TripProvider>().fetchMyTrips();
      context.read<BookingProvider>().fetchUserBookings();
    });
  }

  @override
  Widget build(BuildContext context) {
    // On écoute AuthProvider pour que l'écran se reconstruise si l'utilisateur change.
    final user = context.watch<AuthProvider>().user;

    if (user == null) {
      // Cas de sécurité si l'utilisateur est déconnecté pour une raison quelconque.
      return const Scaffold(body: Center(child: Text('Utilisateur non connecté.')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Mon Profil')),
      body: RefreshIndicator(
        // Permet de rafraîchir les deux listes en même temps.
        onRefresh: () async {
          await context.read<TripProvider>().fetchMyTrips();
          await context.read<BookingProvider>().fetchUserBookings();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildProfileHeader(context, user),
              const SizedBox(height: 24),
              // Affichage conditionnel des sections.
              if (user.isChauffeur)
                _buildMyTripsSection(context)
              else
                _buildDriverStatusSection(context, user),
              const SizedBox(height: 24),
              _buildMyBookingsSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, User user) {
    // CORRIGÉ : La photo de profil vient du ChauffeurProfile.
    final profileImageUrl = user.chauffeurProfile?.identityDocuments.profilePicture.url;
    final hasProfileImage = profileImageUrl != null && profileImageUrl.isNotEmpty;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: hasProfileImage ? NetworkImage(profileImageUrl) : null,
              child: !hasProfileImage ? const Icon(Icons.person, size: 50) : null,
            ),
            const SizedBox(height: 16),
            Text(user.nom, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(user.email, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // CORRIGÉ : La logique de rôle est alignée sur le backend.
                Chip(label: Text(user.role == 'chauffeur' ? 'Chauffeur' : 'Passager')),
                // CORRIGÉ : Le statut vérifié est un booléen.
                if (user.isChauffeurVerified)
                  const Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: Chip(
                      label: Text('Vérifié'),
                      avatar: Icon(Icons.verified, color: Colors.green),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyTripsSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ... (Titre et bouton "Ajouter") ...
            Consumer<TripProvider>(
              builder: (ctx, tripProvider, _) {
                // ... (Gestion des états de chargement, d'erreur et de liste vide) ...
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  // CORRIGÉ : Utilise le bon getter.
                  itemCount: tripProvider.myTrips.length,
                  itemBuilder: (ctx, i) => TripBookingCard(
                    // CORRIGÉ : Utilise le bon widget.
                    trip: tripProvider.myTrips[i],
                    onTap: () => Navigator.of(context).pushNamed('/trip-details', arguments: tripProvider.myTrips[i]),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDriverStatusSection(BuildContext context, User user) {
    // CORRIGÉ : La logique de statut est lue depuis le ChauffeurProfile.
    final status = user.chauffeurProfile?.requestStatus ?? 'none';
    
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ... (Affichage du statut en fonction de 'pending', 'needs_revision', etc.) ...
            const SizedBox(height: 12),
            ElevatedButton(
              // CORRIGÉ : Le bouton navigue maintenant vers l'écran de demande.
              onPressed: () => Navigator.of(context).pushNamed('/become-driver'),
              child: Text(
                status == 'none' || status == 'rejected'
                    ? 'Devenir chauffeur'
                    : 'Modifier ma demande',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyBookingsSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ... (Titre) ...
            Consumer<BookingProvider>(
              builder: (ctx, bookingProvider, _) {
                // ... (Gestion des états de chargement et d'erreur) ...
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  // CORRIGÉ : Utilise les bons getters.
                  itemCount: bookingProvider.userBookings.length,
                  itemBuilder: (ctx, i) {
                    final booking = bookingProvider.userBookings[i];
                    return TripBookingCard(
                      // CORRIGÉ : Utilise le bon widget.
                      trip: booking.trip,
                      booking: booking,
                      onTap: () => Navigator.of(context).pushNamed('/trip-details', arguments: booking.trip),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}