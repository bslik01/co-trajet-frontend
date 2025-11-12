// lib/screens/admin/driver_requests_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/driver_request_card.dart';
import 'request_detail_screen.dart'; // IMPORTANT : On a besoin de l'écran de détail.

class DriverRequestsScreen extends StatefulWidget {
  const DriverRequestsScreen({super.key});

  @override
  State<DriverRequestsScreen> createState() => _DriverRequestsScreenState();
}

class _DriverRequestsScreenState extends State<DriverRequestsScreen> {
  @override
  void initState() {
    super.initState();
    // On rafraîchit les données à chaque fois que l'écran est affiché.
    Future.microtask(() {
      Provider.of<AdminProvider>(context, listen: false).fetchChauffeurRequests();
    });
  }

  /// Navigue vers l'écran de détail pour un utilisateur spécifique.
  void _navigateToDetail(User user) {
    Navigator.of(context).push(
      MaterialPageRoute(
        // On passe l'objet User entier à l'écran de détail.
        builder: (ctx) => RequestDetailScreen(user: user),
      ),
    ).then((_) {
      // BONUS : Lorsque l'on revient de l'écran de détail, on rafraîchit la liste
      // au cas où une demande aurait été activée (et donc retirée de la liste).
      Provider.of<AdminProvider>(context, listen: false).fetchChauffeurRequests();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demandes Chauffeur'),
        actions: [
          // Bouton pour rafraîchir manuellement la liste.
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<AdminProvider>(context, listen: false).fetchChauffeurRequests();
            },
          ),
        ],
      ),
      body: Consumer<AdminProvider>(
        builder: (ctx, adminProvider, _) {
          if (adminProvider.isLoading && adminProvider.requests.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (adminProvider.errorMessage != null && adminProvider.requests.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Erreur: ${adminProvider.errorMessage!}', textAlign: TextAlign.center),
              ),
            );
          }

          if (adminProvider.requests.isEmpty) {
            return const Center(
              child: Text(
                'Aucune demande en attente ou en révision.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }
          
          return RefreshIndicator(
            onRefresh: () => adminProvider.fetchChauffeurRequests(),
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: adminProvider.requests.length,
              itemBuilder: (ctx, i) {
                final User userRequest = adminProvider.requests[i];
                
                // Le DriverRequestCard n'a plus qu'un seul rôle : afficher et être cliquable.
                return DriverRequestCard(
                  user: userRequest,
                  // CORRECTION MAJEURE : L'action est la navigation vers l'écran de détail.
                  onTap: () => _navigateToDetail(userRequest),
                );
              },
            ),
          );
        },
      ),
    );
  }
}