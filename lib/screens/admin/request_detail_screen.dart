// lib/screens/admin/request_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/user.dart';
import '../../models/chauffeur_profile.dart'; // Pour accéder à DocumentStatus
import '../../providers/admin_provider.dart';

class RequestDetailScreen extends StatefulWidget {
  final User user;

  const RequestDetailScreen({super.key, required this.user});

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  // Garder une copie locale de l'utilisateur pour pouvoir la mettre à jour
  late User _user;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
  }
  
  /// Détermine si le profil du chauffeur peut être activé.
  /// Cela n'est possible que si tous les documents requis ont le statut 'approved'.
  bool _canActivateProfile() {
    final profile = _user.chauffeurProfile;
    if (profile == null) return false;

    // Crée une liste de tous les documents à vérifier.
    final allDocs = [
      profile.identityDocuments.idCard,
      profile.identityDocuments.driverLicense,
      profile.identityDocuments.profilePicture,
      profile.vehicleDocuments.vehicleRegistration,
      profile.vehicleDocuments.technicalInspection,
      profile.vehicleDocuments.insuranceCertificate,
      profile.vehicleDocuments.vehiclePictureFront,
      profile.vehicleDocuments.vehiclePictureSide,
    ];

    // Vérifie si l'URL de chaque document est présente et si son statut est 'approved'.
    return allDocs.every((doc) => doc.url.isNotEmpty && doc.status == 'approved');
  }

  /// Gère l'examen (approbation/rejet) d'un document.
  Future<void> _reviewDocument(String documentPath, String status, {String? reason}) async {
    setState(() => _isLoading = true);
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    
    final updatedUser = await adminProvider.reviewDocument(
      userId: _user.id,
      documentPath: documentPath,
      status: status,
      reason: reason,
    );

    if (mounted) {
      if (updatedUser != null) {
        // Met à jour l'état local avec les nouvelles informations de l'utilisateur.
        setState(() {
          _user = updatedUser;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Document mis à jour avec succès.'), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(adminProvider.errorMessage ?? 'Erreur lors de la mise à jour.'), backgroundColor: Colors.red),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  /// Affiche la boîte de dialogue pour entrer la raison du rejet.
  Future<void> _showRejectionDialog(String documentPath) async {
    final reasonController = TextEditingController();
    return showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rejeter le document'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
            labelText: 'Raison du rejet',
            hintText: 'Expliquez pourquoi le document est rejeté',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Annuler')),
          TextButton(
            child: const Text('Confirmer le rejet'),
            onPressed: () {
              if (reasonController.text.trim().isEmpty) return;
              Navigator.of(ctx).pop();
              _reviewDocument(documentPath, 'rejected', reason: reasonController.text.trim());
            },
          ),
        ],
      ),
    );
  }

  /// Gère l'activation complète du profil chauffeur.
  Future<void> _activateProfile() async {
    setState(() => _isLoading = true);
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    final success = await adminProvider.activateChauffeurProfile(_user.id);

     if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil chauffeur activé !'), backgroundColor: Colors.green),
        );
        // On quitte l'écran car la demande est traitée.
        Navigator.of(context).pop();
      } else {
         ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(adminProvider.errorMessage ?? 'Erreur lors de l\'activation.'), backgroundColor: Colors.red),
        );
      }
      setState(() => _isLoading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    final profile = _user.chauffeurProfile;
    if (profile == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text("Ce profil n'a pas de demande chauffeur.")));
    }
    
    return Scaffold(
      appBar: AppBar(
        title: Text(_user.nom),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildActivationSection(),
                const SizedBox(height: 16),
                _buildSectionTitle('Informations Générales'),
                _buildInfoTile('Nom', _user.nom),
                _buildInfoTile('Email', _user.email),
                _buildInfoTile('Statut global', profile.requestStatus, isStatus: true),
                const Divider(height: 32),

                _buildSectionTitle('Documents d\'Identité'),
                _buildDocumentTile('Carte d\'identité', profile.identityDocuments.idCard, 'identityDocuments.idCard'),
                _buildDocumentTile('Permis de conduire', profile.identityDocuments.driverLicense, 'identityDocuments.driverLicense'),
                _buildDocumentTile('Photo de profil', profile.identityDocuments.profilePicture, 'identityDocuments.profilePicture'),
                const Divider(height: 32),
                
                _buildSectionTitle('Détails du Véhicule'),
                _buildInfoTile('Marque', profile.vehicleDetails.make),
                _buildInfoTile('Modèle', profile.vehicleDetails.model),
                _buildInfoTile('Année', profile.vehicleDetails.year?.toString() ?? 'N/A'),
                _buildInfoTile('Immatriculation', profile.vehicleDetails.licensePlate),
                const Divider(height: 32),
                
                _buildSectionTitle('Documents du Véhicule'),
                _buildDocumentTile('Carte Grise', profile.vehicleDocuments.vehicleRegistration, 'vehicleDocuments.vehicleRegistration'),
                _buildDocumentTile('Assurance', profile.vehicleDocuments.insuranceCertificate, 'vehicleDocuments.insuranceCertificate'),
                _buildDocumentTile('Visite Technique', profile.vehicleDocuments.technicalInspection, 'vehicleDocuments.technicalInspection'),
                _buildDocumentTile('Photo Avant', profile.vehicleDocuments.vehiclePictureFront, 'vehicleDocuments.vehiclePictureFront'),
                _buildDocumentTile('Photo de Côté', profile.vehicleDocuments.vehiclePictureSide, 'vehicleDocuments.vehiclePictureSide'),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
    );
  }

  Widget _buildInfoTile(String label, String value, {bool isStatus = false}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: isStatus
            ? Chip(label: Text(value), backgroundColor: _getStatusColor(value).withOpacity(0.2))
            : Text(value, style: Theme.of(context).textTheme.bodyLarge),
      ),
    );
  }

  Widget _buildActivationSection() {
    final canActivate = _canActivateProfile();
    return Card(
      color: canActivate ? Colors.green.shade50 : Colors.orange.shade50,
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              canActivate 
                ? "Tous les documents sont approuvés."
                : "Examinez et approuvez tous les documents pour activer ce profil.",
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Activer le Profil Chauffeur'),
              style: ElevatedButton.styleFrom(
                backgroundColor: canActivate ? Colors.green : Colors.grey,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: canActivate ? _activateProfile : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentTile(String title, DocumentStatus document, String documentPath) {
    final bool isSubmitted = document.url.isNotEmpty;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        title: Text(title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(
              label: Text(document.status), 
              backgroundColor: _getStatusColor(document.status).withOpacity(0.2)
            ),
            if (document.status == 'rejected' && document.rejectionReason.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text('Raison: ${document.rejectionReason}', style: TextStyle(color: Colors.red.shade700)),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.visibility),
              color: Colors.blue.shade700,
              tooltip: 'Voir le document',
              onPressed: !isSubmitted ? null : () async {
                final uri = Uri.parse(document.url);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.check_circle),
              color: Colors.green.shade700,
              tooltip: 'Approuver',
              onPressed: !isSubmitted || document.status == 'approved' 
                ? null 
                : () => _reviewDocument(documentPath, 'approved'),
            ),
            IconButton(
              icon: const Icon(Icons.cancel),
              color: Colors.red.shade700,
              tooltip: 'Rejeter',
              onPressed: !isSubmitted || document.status == 'rejected'
                ? null
                : () => _showRejectionDialog(documentPath),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'approved': return Colors.green;
      case 'rejected':
      case 'needs_revision': return Colors.red;
      case 'pending': return Colors.orange;
      default: return Colors.grey;
    }
  }
}