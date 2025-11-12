// lib/screens/driver/driver_bookings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/trip_provider.dart';
import '../../providers/booking_provider.dart';
import '../../models/trip.dart';
import '../../models/booking.dart';

class DriverBookingsScreen extends StatefulWidget {
  const DriverBookingsScreen({super.key});

  @override
  State<DriverBookingsScreen> createState() => _DriverBookingsScreenState();
}

class _DriverBookingsScreenState extends State<DriverBookingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TripProvider>(context, listen: false).fetchMyTripsWithBookings();
    });
  }

  Future<void> _refresh(BuildContext context) async {
    await Provider.of<TripProvider>(context, listen: false).fetchMyTripsWithBookings();
  }

  @override
  Widget build(BuildContext context) {
    final tripProvider = context.watch<TripProvider>();
    final bookingProvider = context.watch<BookingProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Réservations de mes trajets')),
      body: _buildBody(tripProvider, bookingProvider),
    );
  }

  Widget _buildBody(TripProvider tripProvider, BookingProvider bookingProvider) {
    // 1. On vérifie l'état de chargement AVEC LE BON GETTER
    // CORRECTION : Utilisation de 'isMyTripsWithBookingsLoading'
    if (tripProvider.isMyTripsWithBookingsLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2. On vérifie s'il y a une erreur
    if (tripProvider.myTripsWithBookingsError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                tripProvider.myTripsWithBookingsError!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.red),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => _refresh(context),
                child: const Text('Réessayer'),
              )
            ],
          ),
        ),
      );
    }

    // 3. On vérifie si la liste est vide
    if (tripProvider.myTripsWithBookings.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _refresh(context),
        child: ListView( // ListView permet au RefreshIndicator de fonctionner même quand la liste est vide
          children: const [
            SizedBox(height: 150), // Un peu d'espace pour centrer verticalement
            Center(
              child: Text(
                'Vous n\'avez aucun trajet avec des réservations.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
          ],
        ),
      );
    }

    // 4. Si tout va bien, on affiche la liste
    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: ListView.builder(
        itemCount: tripProvider.myTripsWithBookings.length,
        itemBuilder: (ctx, index) {
          final Trip trip = tripProvider.myTripsWithBookings[index];
          final List<Booking> bookings = trip.bookings ?? [];

          return ExpansionTile(
            title: Text(
              '${trip.villeDepart} → ${trip.villeArrivee} | ${trip.dateDepart.toLocal().toString().split(' ')[0]}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            children: bookings.isEmpty
                ? [
                    const ListTile(
                      title: Text(
                        'Aucune réservation pour ce trajet',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  ]
                : bookings.map((booking) {
                    return ListTile(
                      title: Text(
                        '${booking.passenger?.nom ?? "Passager inconnu"} - ${booking.seatsBooked} place(s)',
                      ),
                      subtitle: Text('Statut: ${booking.status}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (booking.status == 'en_attente') ...[
                            IconButton(
                              icon: const Icon(Icons.check, color: Colors.green),
                              onPressed: () async {
                                await bookingProvider.acceptBooking(booking.id);
                                await _refresh(context);
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.red),
                              onPressed: () async {
                                await bookingProvider.refuseBooking(booking.id);
                                await _refresh(context);
                              },
                            ),
                          ]
                        ],
                      ),
                    );
                  }).toList(),
          );
        },
      ),
    );
  }
}