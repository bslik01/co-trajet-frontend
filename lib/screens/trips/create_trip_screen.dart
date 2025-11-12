// lib/screens/trips/create_trip_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/trip_provider.dart';

class CreateTripScreen extends StatefulWidget {
  const CreateTripScreen({super.key});

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final _departureCityController = TextEditingController();
  final _arrivalCityController = TextEditingController();
  final _seatsController = TextEditingController();
  final _priceController = TextEditingController();
  DateTime? _selectedDate;

  @override
  void dispose() {
    _departureCityController.dispose();
    _arrivalCityController.dispose();
    _seatsController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _presentDatePicker() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 1),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate ?? now),
    );
    if (pickedTime == null) return;

    setState(() {
      _selectedDate = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Veuillez sélectionner une date et une heure.'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    final tripProvider = Provider.of<TripProvider>(context, listen: false);

    // --- DÉBUT DE LA CORRECTION CRITIQUE ---
    final success = await tripProvider.createTrip(
      // CORRIGÉ : Utilisation des bons noms de paramètres.
      villeDepart: _departureCityController.text.trim(),
      villeArrivee: _arrivalCityController.text.trim(),
      // CORRIGÉ : Envoi de l'objet DateTime directement.
      dateDepart: _selectedDate!,
      placesDisponibles: int.parse(_seatsController.text.trim()),
      prix: double.parse(_priceController.text.trim()),
    );
    // --- FIN DE LA CORRECTION CRITIQUE ---

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Trajet publié avec succès !'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          // CORRIGÉ : Utilise 'myTripsError' car la création affecte la liste "mes trajets".
          content: Text(tripProvider.myTripsError ?? 'Erreur lors de la publication'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Publier un trajet')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            // AMÉLIORATION : Utilisation de Column pour une meilleure structure visuelle.
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTextField(
                  controller: _departureCityController,
                  labelText: 'Ville de départ',
                  icon: Icons.location_on_outlined,
                  validator: _validateCity,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _arrivalCityController,
                  labelText: 'Ville d\'arrivée',
                  icon: Icons.flag_outlined,
                  validator: (value) {
                    final cityError = _validateCity(value);
                    if (cityError != null) return cityError;
                    if (value!.trim().toLowerCase() == _departureCityController.text.trim().toLowerCase()) {
                      return 'Les villes doivent être différentes.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _seatsController,
                        labelText: 'Places',
                        icon: Icons.event_seat_outlined,
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Requis';
                          final seats = int.tryParse(v);
                          if (seats == null) return 'Invalide';
                          if (seats <= 0) return '> 0';
                          if (seats > 8) return 'Max 8';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField(
                        controller: _priceController,
                        labelText: 'Prix (FCFA)',
                        icon: Icons.payments_outlined,
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Requis';
                          final price = double.tryParse(v);
                          if (price == null) return 'Invalide';
                          if (price <= 0) return '> 0';
                          if (price > 50000) return 'Max 50000';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // --- Section de sélection de la date ---
                Card(
                  elevation: 0,
                  color: Colors.grey[100],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Date et heure de départ', style: Theme.of(context).textTheme.bodySmall),
                            Text(
                              _selectedDate == null
                                  ? 'Non sélectionné'
                                  : DateFormat('EEE d MMM yyyy à HH:mm', 'fr_FR').format(_selectedDate!),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_calendar_outlined),
                          onPressed: _presentDatePicker,
                          color: Theme.of(context).primaryColor,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Consumer<TripProvider>(
                  builder: (ctx, tripProvider, _) {
                    // CORRIGÉ : Utilise l'état de chargement correct 'isMyTripsLoading'.
                    return tripProvider.isMyTripsLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('Publier le trajet'),
                          );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper pour factoriser le code des champs de texte
  TextFormField _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      keyboardType: keyboardType,
      validator: validator,
      textCapitalization: TextCapitalization.words,
    );
  }

  String? _validateCity(String? value) {
    if (value == null || value.trim().isEmpty) return 'Champ requis';
    if (value.trim().length < 2) return 'Trop court';
    return null;
  }
}