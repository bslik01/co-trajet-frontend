// lib/widgets/trip_card.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../models/trip.dart';
import '../providers/auth_provider.dart';
import '../screens/trips/trip_detail_screen.dart';

class TripCard extends StatelessWidget {
  final Trip trip;

  const TripCard({Key? key, required this.trip}) : super(key: key);

  Future<void> _ensureLocaleInitialized() async {
    await initializeDateFormatting('fr_FR', null);
  }

  String _formatDate(DateTime date) {
    try {
      return DateFormat('EEE d MMM yyyy', 'fr_FR').format(date);
    } catch (e) {
      // Fallback format if locale is not ready
      return DateFormat('dd/MM/yyyy').format(date);
    }
  }

  String _formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _ensureLocaleInitialized(),
      builder: (context, snapshot) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          clipBehavior: Clip.antiAlias, // Pour que l'effet de ripple soit contenu dans les bords arrondis
          child: InkWell( // Rendre la carte cliquable
            onTap: () {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);

              if (authProvider.isAuthenticated && authProvider.user != null) {
                // Si connecté, naviguer vers les détails
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => TripDetailScreen(tripId: trip.id)),
                );
              } else {
                // Si non connecté, afficher un message et rediriger vers la connexion
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Veuillez vous connecter pour voir les détails.'),
                    backgroundColor: Colors.amber[800],
                  ),
                );
                Navigator.of(context).pushNamed('/login');
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${trip.villeDepart} → ${trip.villeArrivee}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        '${trip.prix.toStringAsFixed(0)} FCFA', // Affiche le prix sans décimales
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                      SizedBox(width: 8),
                      Text(_formatDate(trip.dateDepart)),
                      SizedBox(width: 16),
                      Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                      SizedBox(width: 8),
                      Text(_formatTime(trip.dateDepart)),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.person, size: 16, color: Colors.grey[600]),
                      SizedBox(width: 8),
                      Text(trip.conducteur.nom),
                      Spacer(),
                      Icon(Icons.event_seat, size: 16, color: Colors.grey[600]),
                      SizedBox(width: 8),
                      Text('${trip.placesDisponibles} places'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
