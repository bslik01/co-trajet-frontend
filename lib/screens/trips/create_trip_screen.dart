// lib/screens/trips/create_trip_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/trip_provider.dart';

class CreateTripScreen extends StatefulWidget {
  @override
  _CreateTripScreenState createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final _departController = TextEditingController();
  final _arriveeController = TextEditingController();
  final _dateController = TextEditingController();
  final _placesController = TextEditingController();
  final _prixController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _departController.dispose();
    _arriveeController.dispose();
    _dateController.dispose();
    _placesController.dispose();
    _prixController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final tripProvider = Provider.of<TripProvider>(context, listen: false);
    final success = await tripProvider.createTrip(
      villeDepart: _departController.text,
      villeArrivee: _arriveeController.text,
      dateDepart: _dateController.text,
      placesDisponibles: int.parse(_placesController.text),
      prix: double.parse(_prixController.text),
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Trajet créé avec succès!'))
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tripProvider.errorMessage ?? 'Une erreur est survenue'),
          backgroundColor: Colors.red,
        )
      );
    }
  }

  Future<void> _presentDatePicker() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 1),
    );
    if (pickedDate == null) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (pickedTime == null) return;

    setState(() {
      _dateController.text = DateFormat('dd/MM/yyyy HH:mm').format(DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Publier un trajet')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _departController,
                  decoration: InputDecoration(labelText: 'Ville de départ'),
                  validator: (v) => v!.isEmpty ? 'Champ requis' : null,
                ),
                TextFormField(
                  controller: _arriveeController,
                  decoration: InputDecoration(labelText: 'Ville d\'arrivée'),
                  validator: (v) => v!.isEmpty ? 'Champ requis' : null,
                ),
                TextFormField(
                  controller: _placesController,
                  decoration: InputDecoration(labelText: 'Places disponibles'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty ? 'Champ requis' : null,
                ),
                TextFormField(
                  controller: _prixController,
                  decoration: InputDecoration(labelText: 'Prix par place (FCFA)'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty ? 'Champ requis' : null,
                ),
                SizedBox(height: 20),
                TextFormField(
                  controller: _dateController,
                  decoration: InputDecoration(labelText: 'Date et heure de départ'),
                  readOnly: true,
                  onTap: _presentDatePicker,
                  validator: (v) => v!.isEmpty ? 'Champ requis' : null,
                ),
                SizedBox(height: 30),
                _isLoading
                    ? CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _submitForm,
                        child: Text('Publier le trajet'),
                        style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15)),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
