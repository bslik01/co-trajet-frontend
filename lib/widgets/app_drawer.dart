// lib/widgets/app_drawer.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    // Helper pour la déconnexion, gérant la navigation.
    Future<void> logoutAndNavigate() async {
      await authProvider.logout();
      if (context.mounted) {
        // Ferme le drawer avant de naviguer.
        Navigator.of(context).pop();
        // Remplace toute la pile par l'écran de connexion.
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    }

    return Drawer(
      child: Column(
        children: <Widget>[
          AppBar(
            title: Text(user != null ? 'Bonjour, ${user.nom}' : 'Menu'),
            automaticallyImplyLeading: false, // N'affiche pas le bouton "retour" dans le drawer.
          ),
          // --- Section Principale ---
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Accueil'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushReplacementNamed('/home');
            },
          ),
          if (user != null) ...[
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Mon Profil'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed('/profile');
              },
            ),
            ListTile(
              leading: const Icon(Icons.dashboard_outlined),
              title: const Text('Tableau de bord'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed('/dashboard');
              },
            ),
            ListTile(
              leading: const Icon(Icons.chat_bubble_outline),
              title: const Text('Messages'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed('/conversations');
              },
            ),
            ListTile(
              leading: const Icon(Icons.payment_outlined),
              title: const Text('Paiements'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed('/payment-summary');
              },
            ),
          ],
          
          const Divider(),

          // --- Section Chauffeur ---
          if (user != null)
            // Si l'utilisateur EST un chauffeur, on affiche ses deux actions.
            if (user.isChauffeur) ...[
              ListTile(
                leading: const Icon(Icons.add_circle_outline),
                title: const Text('Publier un trajet'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushNamed('/create-trip');
                },
              ),
              ListTile(
                leading: const Icon(Icons.book_online),
                title: const Text('Réservations de mes trajets'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushNamed('/driver-bookings');
                },
              ),
            ] else ...[
              // SINON, on affiche le statut de sa demande pour le devenir.
              _buildDriverApplicationStatus(context, user)
            ],

          // --- Section Admin ---
          if (user?.isAdmin ?? false)
            ListTile(
              leading: const Icon(Icons.admin_panel_settings_outlined),
              title: const Text('Tableau de Bord Admin'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed('/admin');
              },
            ),
          
          const Spacer(), // Pousse l'élément suivant vers le bas.

          // --- Section Authentification ---
          const Divider(),
          ListTile(
            leading: Icon(user != null ? Icons.logout : Icons.login),
            title: Text(user != null ? 'Déconnexion' : 'Connexion'),
            onTap: user != null
                ? logoutAndNavigate
                : () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pushNamed('/login');
                  },
          ),
        ],
      ),
    );
  }

  /// Construit le widget indiquant le statut de la demande pour devenir chauffeur.
  /// Cette fonction n'est appelée que si l'utilisateur n'est PAS déjà chauffeur.
  Widget _buildDriverApplicationStatus(BuildContext context, user) {
    final status = user.chauffeurProfile?.requestStatus ?? 'none';
    
    switch (status) {
      case 'pending':
        return const ListTile(
          leading: Icon(Icons.hourglass_top),
          title: Text('Demande en cours'),
          enabled: false,
        );
      case 'needs_revision':
      case 'rejected':
      case 'none':
      default:
        return ListTile(
          leading: const Icon(Icons.drive_eta_outlined),
          title: Text(status == 'none' ? 'Devenir Chauffeur' : 'Modifier ma demande'),
          onTap: () {
            Navigator.of(context).pop();
            Navigator.of(context).pushNamed('/become-driver');
          },
        );
    }
  }
}