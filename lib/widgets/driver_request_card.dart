// lib/widgets/driver_request_card.dart

import 'package:flutter/material.dart';
import '../models/user.dart';

/// Un widget simplifié qui affiche un résumé d'une demande de chauffeur.
///
/// Son unique rôle est d'afficher les informations clés (nom, statut) et
/// de réagir à un appui (`onTap`) pour naviguer vers l'écran de détail.
class DriverRequestCard extends StatelessWidget {
  final User user;
  // CORRIGÉ : Les callbacks onApprove/onReject sont remplacés par un simple onTap.
  final VoidCallback onTap;

  const DriverRequestCard({
    super.key,
    required this.user,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // On garde un accès facile au profil.
    final profile = user.chauffeurProfile;
    if (profile == null) {
      // Cas de sécurité si le profil est manquant.
      return const Card(child: ListTile(title: Text("Données de profil invalides")));
    }

    // AMÉLIORATION : Utilisation de InkWell pour un effet visuel au toucher.
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
      clipBehavior: Clip.antiAlias, // Pour que l'effet InkWell soit bien contenu.
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Colonne pour le nom et l'email
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.nom,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: TextStyle(color: Colors.grey[600]),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Chip pour afficher le statut de manière visible
              Chip(
                label: Text(_getStatusText(profile.requestStatus)),
                backgroundColor: _getStatusColor(profile.requestStatus).withOpacity(0.2),
                labelStyle: TextStyle(
                  color: _getStatusColor(profile.requestStatus),
                  fontWeight: FontWeight.bold,
                ),
                side: BorderSide.none,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Helpers pour le statut (conservés car utiles) ---

  String _getStatusText(String status) {
    switch (status) {
      case 'pending': return 'En attente';
      case 'approved': return 'Approuvé';
      case 'rejected': return 'Rejeté';
      case 'needs_revision': return 'En révision';
      default: return 'Inconnu';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'approved': return Colors.green;
      case 'rejected': return Colors.red;
      case 'needs_revision': return Colors.blueAccent;
      default: return Colors.grey;
    }
  }
}