// lib/screens/trips/trip_details_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/trip.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';

class TripDetailsScreen extends StatefulWidget {
  final Trip trip;

  const TripDetailsScreen({super.key, required this.trip});

  @override
  State<TripDetailsScreen> createState() => _TripDetailsScreenState();
}

class _TripDetailsScreenState extends State<TripDetailsScreen> {
  final _seatsController = TextEditingController(text: '1');
  int _seatsToBook = 1;

  @override
  void initState() {
    super.initState();
    _seatsController.addListener(_updateSeats);
  }

  @override
  void dispose() {
    _seatsController.removeListener(_updateSeats);
    _seatsController.dispose();
    super.dispose();
  }

  void _updateSeats() {
    final seats = int.tryParse(_seatsController.text) ?? 1;
    if (seats > 0 && seats <= widget.trip.placesDisponibles) {
      setState(() {
        _seatsToBook = seats;
      });
    }
  }

  Future<void> _submitBooking() async {
    final bookingProvider = Provider.of<BookingProvider>(context, listen: false);

    final success = await bookingProvider.requestBooking(
      tripId: widget.trip.id,
      seatsBooked: _seatsToBook,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Réservation effectuée avec succès !'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(bookingProvider.errorMessage ??
              'Erreur lors de la réservation.'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détails du trajet')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTripDetails(context),
              const SizedBox(height: 24),
              _buildBookingSection(context),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // 🧭 SECTION : Détails du trajet
  // =========================================================
  Widget _buildTripDetails(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildRouteInfo(context),
            const Divider(height: 32),
            _buildInfoTile(
              context,
              Icons.calendar_today_outlined,
              'Date',
              DateFormat('EEEE d MMMM yyyy', 'fr_FR')
                  .format(widget.trip.dateDepart),
            ),
            _buildInfoTile(
              context,
              Icons.access_time_outlined,
              'Heure',
              DateFormat('HH:mm', 'fr_FR').format(widget.trip.dateDepart),
            ),
            _buildInfoTile(
              context,
              Icons.payments_outlined,
              'Prix par place',
              '${widget.trip.prix.toStringAsFixed(0)} FCFA',
            ),
            _buildInfoTile(
              context,
              Icons.event_seat_outlined,
              'Places restantes',
              '${widget.trip.placesDisponibles}',
            ),
            const Divider(height: 32),
            _buildDriverInfo(context),
          ],
        ),
      ),
    );
  }

  Widget _buildRouteInfo(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.trip.villeDepart,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Text('Départ', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: Icon(Icons.arrow_forward_rounded, color: Colors.blue),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                widget.trip.villeArrivee,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Text('Arrivée', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile(
      BuildContext context, IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }

  Widget _buildDriverInfo(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.blueAccent.shade100,
        child: Text(
          widget.trip.conducteur.nom.isNotEmpty
              ? widget.trip.conducteur.nom[0].toUpperCase()
              : '?',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      title: Text(widget.trip.conducteur.nom),
      subtitle: const Text('Conducteur'),
    );
  }

  // =========================================================
  // 🎟️ SECTION : Réservation
  // =========================================================
  Widget _buildBookingSection(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    if (!authProvider.isAuthenticated) {
      return _buildLoginPrompt(context);
    }

    // Empêche le chauffeur de réserver son propre trajet
    if (widget.trip.conducteur.id == authProvider.user?.id) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.info_outline, color: Colors.blue),
          title: Text('C’est votre trajet.'),
        ),
      );
    }

    // Empêche la réservation si le trajet est complet
    if (widget.trip.placesDisponibles == 0) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.error_outline, color: Colors.red),
          title: Text('Ce trajet est complet.'),
        ),
      );
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Réserver des places',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _seatsController,
              decoration: InputDecoration(
                labelText: 'Nombre de places',
                helperText: 'Max: ${widget.trip.placesDisponibles}',
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Prix total:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                Text(
                  '${(widget.trip.prix * _seatsToBook).toStringAsFixed(0)} FCFA',
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Consumer<BookingProvider>(
              builder: (ctx, bookingProvider, _) =>
                  bookingProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ElevatedButton.icon(
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('Confirmer la réservation'),
                          onPressed: _submitBooking,
                          style: ElevatedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 12),
                            textStyle: const TextStyle(fontSize: 18),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // 🔒 SECTION : Invite à se connecter
  // =========================================================
  Widget _buildLoginPrompt(BuildContext context) {
    return Card(
      color: Colors.blue.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Connectez-vous pour pouvoir réserver ce trajet.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.login),
              onPressed: () => Navigator.pushNamed(context, '/login'),
              label: const Text('Se connecter ou S\'inscrire'),
            ),
          ],
        ),
      ),
    );
  }
}
