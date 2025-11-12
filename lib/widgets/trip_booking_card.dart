// lib/widgets/trip_booking_card.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Assurez-vous d'avoir intl dans pubspec.yaml
import '../models/trip.dart';
import '../models/booking.dart';

/// Un widget polyvalent pour afficher soit un trajet (du point de vue du chauffeur)
/// soit une réservation (du point de vue du passager).
class TripBookingCard extends StatelessWidget {
  /// Le trajet à afficher. Toujours requis.
  final Trip trip;
  
  /// La réservation associée. Si non-nul, la carte s'affiche en mode "passager".
  final Booking? booking;
  
  /// Callback pour quand la carte est pressée.
  final VoidCallback? onTap;

  const TripBookingCard({
    super.key,
    required this.trip,
    this.booking,
    this.onTap,
  });

  // Helper pour déterminer si la carte est en mode "réservation passager".
  bool get isBookingView => booking != null;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final primaryColor = Theme.of(context).primaryColor;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Ligne de Titre (Ville de départ -> Ville d'arrivée) ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      // CORRIGÉ : Utilisation des bons noms de champs.
                      '${trip.villeDepart} → ${trip.villeArrivee}',
                      style: textTheme.titleLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isBookingView) _buildBookingStatus(),
                ],
              ),
              const SizedBox(height: 12),

              // --- Ligne Date et Heure ---
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey[700]),
                  const SizedBox(width: 8),
                  // On utilise le même champ 'dateDepart' pour la date et l'heure.
                  Text(DateFormat('EEE d MMM yyyy', 'fr_FR').format(trip.dateDepart)),
                  const SizedBox(width: 16),
                  Icon(Icons.access_time, size: 16, color: Colors.grey[700]),
                  const SizedBox(width: 8),
                  // CORRIGÉ : L'heure est formatée depuis le DateTime, pas lue d'un champ séparé.
                  Text(DateFormat('HH:mm', 'fr_FR').format(trip.dateDepart)),
                ],
              ),
              const SizedBox(height: 12),

              // --- Ligne Places et Prix ---
              Row(
                children: [
                  Icon(isBookingView ? Icons.person_outline : Icons.event_seat_outlined, size: 16, color: Colors.grey[700]),
                  const SizedBox(width: 8),
                  // Affiche les places réservées ou les places disponibles.
                  Text(
                    isBookingView
                        // CORRIGÉ : Utilise 'seatsBooked'.
                        ? '${booking!.seatsBooked} place(s) réservée(s)'
                        // CORRIGÉ : Utilise 'placesDisponibles'.
                        : '${trip.placesDisponibles} places restantes',
                  ),
                  const Spacer(),
                  Text(
                    // CORRIGÉ : Utilise 'prix' et calcule le total si c'est une réservation.
                    '${isBookingView ? (trip.prix * booking!.seatsBooked) : trip.prix} FCFA',
                    style: textTheme.titleMedium?.copyWith(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              // SUPPRIMÉ : Les boutons d'action 'Accepter/Refuser' ont été retirés
              // car cette fonctionnalité n'existe pas dans le backend.
            ],
          ),
        ),
      ),
    );
  }

  /// Affiche le statut de la réservation, aligné sur la logique backend.
  Widget _buildBookingStatus() {
    // CORRIGÉ : La logique de statut est alignée sur le backend ('confirmed', 'cancelled').
    final status = booking?.status ?? '';
    final Color color;
    final String text;

    switch (status) {
      case 'confirmed':
        color = Colors.green;
        text = 'Confirmée';
        break;
      case 'cancelled':
        color = Colors.red;
        text = 'Annulée';
        break;
      default:
        color = Colors.grey;
        text = 'Inconnu';
    }

    return Chip(
      label: Text(text),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.bold),
      backgroundColor: color.withOpacity(0.15),
      side: BorderSide.none,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}