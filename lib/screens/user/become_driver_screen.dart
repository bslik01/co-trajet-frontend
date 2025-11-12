// lib/screens/user/become_driver_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../models/chauffeur_profile.dart';
import '../../providers/auth_provider.dart';
import '../../services/cloudinary_service.dart';

class BecomeDriverScreen extends StatefulWidget {
  const BecomeDriverScreen({super.key});

  @override
  State<BecomeDriverScreen> createState() => _BecomeDriverScreenState();
}

class _BecomeDriverScreenState extends State<BecomeDriverScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // AMÉLIORATION : Utilisation de Map pour gérer dynamiquement les champs et les fichiers.
  final Map<String, TextEditingController> _vehicleControllers = {
    'make': TextEditingController(),
    'model': TextEditingController(),
    'year': TextEditingController(),
    'color': TextEditingController(),
    'licensePlate': TextEditingController(),
  };

  final Map<String, File?> _pickedFiles = {};
  final Map<String, String?> _existingUrls = {};

  @override
  void initState() {
    super.initState();
    // AMÉLIORATION : Pré-remplit le formulaire avec les données existantes de l'utilisateur.
    // Cela permet de modifier une demande en cours de révision.
    final userProfile = context.read<AuthProvider>().user?.chauffeurProfile;
    if (userProfile != null) {
      _vehicleControllers['make']?.text = userProfile.vehicleDetails.make;
      _vehicleControllers['model']?.text = userProfile.vehicleDetails.model;
      _vehicleControllers['year']?.text = userProfile.vehicleDetails.year?.toString() ?? '';
      _vehicleControllers['color']?.text = userProfile.vehicleDetails.color;
      _vehicleControllers['licensePlate']?.text = userProfile.vehicleDetails.licensePlate;

      _existingUrls['idCard'] = userProfile.identityDocuments.idCard.url;
      _existingUrls['driverLicense'] = userProfile.identityDocuments.driverLicense.url;
      _existingUrls['profilePicture'] = userProfile.identityDocuments.profilePicture.url;
      
      _existingUrls['vehicleRegistration'] = userProfile.vehicleDocuments.vehicleRegistration.url;
      _existingUrls['technicalInspection'] = userProfile.vehicleDocuments.technicalInspection.url;
      _existingUrls['insuranceCertificate'] = userProfile.vehicleDocuments.insuranceCertificate.url;
      _existingUrls['vehiclePictureFront'] = userProfile.vehicleDocuments.vehiclePictureFront.url;
      _existingUrls['vehiclePictureSide'] = userProfile.vehicleDocuments.vehiclePictureSide.url;
    }
  }

  @override
  void dispose() {
    for (var controller in _vehicleControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage(String docKey) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile != null) {
      setState(() {
        _pickedFiles[docKey] = File(pickedFile.path);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    final Map<String, String> uploadedUrls = {};

    try {
      // 1. Uploader uniquement les fichiers nouvellement sélectionnés.
      for (var entry in _pickedFiles.entries) {
        final docKey = entry.key;
        final file = entry.value;
        if (file != null) {
          // CORRIGÉ : Utilise l'instance singleton de CloudinaryService.
          final url = await CloudinaryService().uploadDocument(file);
          if (url != null) {
            uploadedUrls[docKey] = url;
          } else {
            throw Exception('L\'upload du document "$docKey" a échoué.');
          }
        }
      }

      // 2. Préparer le corps de la requête (payload) au format attendu par l'API.
      final requestData = {
        'identityDocuments': {
          'idCard': {'url': uploadedUrls['idCard'] ?? _existingUrls['idCard']},
          'driverLicense': {'url': uploadedUrls['driverLicense'] ?? _existingUrls['driverLicense']},
          'profilePicture': {'url': uploadedUrls['profilePicture'] ?? _existingUrls['profilePicture']},
        },
        'vehicleDetails': {
          'make': _vehicleControllers['make']!.text.trim(),
          'model': _vehicleControllers['model']!.text.trim(),
          'year': int.tryParse(_vehicleControllers['year']!.text.trim()),
          'color': _vehicleControllers['color']!.text.trim(),
          'licensePlate': _vehicleControllers['licensePlate']!.text.trim().toUpperCase(),
        },
        'vehicleDocuments': {
          'vehicleRegistration': {'url': uploadedUrls['vehicleRegistration'] ?? _existingUrls['vehicleRegistration']},
          'technicalInspection': {'url': uploadedUrls['technicalInspection'] ?? _existingUrls['technicalInspection']},
          'insuranceCertificate': {'url': uploadedUrls['insuranceCertificate'] ?? _existingUrls['insuranceCertificate']},
          'vehiclePictureFront': {'url': uploadedUrls['vehiclePictureFront'] ?? _existingUrls['vehiclePictureFront']},
          'vehiclePictureSide': {'url': uploadedUrls['vehiclePictureSide'] ?? _existingUrls['vehiclePictureSide']},
        },
      };

      // 3. Appeler le provider avec le payload correct.
      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.submitDriverRequest(requestData);

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demande envoyée avec succès !'), backgroundColor: Colors.green),
        );
        Navigator.of(context).pop();
      } else {
        throw Exception(authProvider.errorMessage ?? 'Une erreur est survenue.');
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Theme.of(context).colorScheme.error),
      );
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final profile = user?.chauffeurProfile;

    // Si l'utilisateur est déjà chauffeur vérifié, on affiche un message
    if (user?.isChauffeur == true) {
      return Scaffold(
        appBar: AppBar(title: const Text('Statut Chauffeur')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, size: 100, color: Colors.green),
                const SizedBox(height: 24),
                Text(
                  'Vous êtes déjà chauffeur vérifié !',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Vous pouvez maintenant publier des trajets et accepter des passagers.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pushReplacementNamed('/create-trip'),
                  icon: const Icon(Icons.add),
                  label: const Text('Publier un trajet'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Si une demande est en attente, on affiche le statut
    if (profile != null && profile.requestStatus == 'pending') {
      return Scaffold(
        appBar: AppBar(title: const Text('Demande en cours')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.hourglass_empty, size: 100, color: Colors.orange),
                const SizedBox(height: 24),
                Text(
                  'Demande en cours de traitement',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Votre demande pour devenir chauffeur est en cours d\'examen par nos administrateurs. Vous recevrez une notification dès qu\'elle sera traitée.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Retour'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Devenir Chauffeur')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  if (profile != null && profile.requestStatus != 'none')
                    _buildStatusBanner(profile),
                  
                  // --- Section Documents d'Identité ---
                  _buildSectionTitle('Documents d\'Identité'),
                  // CORRIGÉ : Ajout de tous les champs de document requis.
                  _buildImageSelector('Carte d\'identité', 'idCard'),
                  _buildImageSelector('Permis de conduire', 'driverLicense'),
                  _buildImageSelector('Photo de profil', 'profilePicture'),
                  
                  // --- Section Détails du Véhicule ---
                  _buildSectionTitle('Détails du Véhicule'),
                  _buildTextField('make', 'Marque (ex: Toyota)'),
                  _buildTextField('model', 'Modèle (ex: Yaris)'),
                  _buildTextField('year', 'Année', keyboardType: TextInputType.number),
                  _buildTextField('color', 'Couleur'),
                  _buildTextField('licensePlate', 'Immatriculation'),

                  // --- Section Documents du Véhicule ---
                  _buildSectionTitle('Documents du Véhicule'),
                  _buildImageSelector('Carte Grise', 'vehicleRegistration'),
                  _buildImageSelector('Visite Technique', 'technicalInspection'),
                  _buildImageSelector('Attestation d\'assurance', 'insuranceCertificate'),
                  _buildImageSelector('Photo avant du véhicule', 'vehiclePictureFront'),
                  _buildImageSelector('Photo de côté du véhicule', 'vehiclePictureSide'),
                  
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: const Text('Soumettre ma demande'),
                  ),
                ],
              ),
            ),
    );
  }

  // -- Widgets d'aide --

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24.0, bottom: 8.0),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }

  Widget _buildTextField(String key, String label, {TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: _vehicleControllers[key],
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        keyboardType: keyboardType,
        validator: (value) => (value == null || value.trim().isEmpty) ? 'Ce champ est requis.' : null,
      ),
    );
  }

  Widget _buildImageSelector(String title, String docKey) {
    final file = _pickedFiles[docKey];
    final url = _existingUrls[docKey];
    final hasImage = file != null || (url != null && url.isNotEmpty);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (hasImage)
              Image.file(file!, height: 150)
            else
              IconButton(
                icon: const Icon(Icons.add_a_photo, size: 40),
                onPressed: () => _pickImage(docKey),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBanner(ChauffeurProfile profile) {
    if (profile.requestStatus == 'needs_revision') {
      return Card(
        color: Colors.orange.shade50,
        child: const ListTile(
          leading: Icon(Icons.info_outline, color: Colors.orange),
          title: Text('Votre demande nécessite des modifications.'),
          subtitle: Text('Veuillez corriger les documents ou informations signalés par l\'administrateur et soumettre à nouveau.'),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}