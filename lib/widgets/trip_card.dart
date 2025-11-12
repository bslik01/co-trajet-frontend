// lib/widgets/trip_card.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/trip.dart';

/// Affiche un résumé d'un trajet, typiquement dans une liste de résultats de recherche.
class TripCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback? onTap;

  const TripCard({super.key, required this.trip, this.onTap});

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
              // --- Ligne de Titre (Villes et Prix) ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      // CORRIGÉ : Utilisation des noms de champs corrects.
                      '${trip.villeDepart} → ${trip.villeArrivee}',
                      style: textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    // CORRIGÉ : Utilise 'prix'.
                    '${trip.prix.toStringAsFixed(0)} FCFA',
                    style: textTheme.titleLarge?.copyWith(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // --- Ligne Date et Heure ---
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey[700]),
                  const SizedBox(width: 8),
                  Text(DateFormat('EEE d MMM yyyy', 'fr_FR').format(trip.dateDepart)),
                  const SizedBox(width: 16),
                  Icon(Icons.access_time, size: 16, color: Colors.grey[700]),
                  const SizedBox(width: 8),
                  // CORRIGÉ : L'heure est formatée depuis le DateTime.
                  Text(DateFormat('HH:mm', 'fr_FR').format(trip.dateDepart)),
                ],
              ),
              const SizedBox(height: 12),

              // --- Ligne Conducteur et Places ---
              Row(
                children: [
                  Icon(Icons.person_outline, size: 16, color: Colors.grey[700]),
                  const SizedBox(width: 8),
                  // CORRIGÉ : Utilise 'conducteur.nom'.
                  Text(trip.conducteur.nom),
                  const Spacer(),
                  Icon(Icons.event_seat_outlined, size: 16, color: Colors.grey[700]),
                  const SizedBox(width: 8),
                  // AMÉLIORATION : La logique de statut est maintenant dérivée des données.
                  _buildAvailableSeatsStatus(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Construit le widget qui affiche le nombre de places ou le statut "Complet".
  Widget _buildAvailableSeatsStatus() {
    // CORRIGÉ : Utilise 'placesDisponibles'.
    if (trip.placesDisponibles > 0) {
      return Text('${trip.placesDisponibles} places restantes');
    } else {
      return Chip(
        label: const Text('Complet'),
        labelStyle: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
        backgroundColor: Colors.orange.withOpacity(0.15),
        side: BorderSide.none,
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 4),
      );
    }
  }
}