// lib/screens/user/my_bookings_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/trip_booking_card.dart';
import '../../models/booking.dart';
import '../../models/trip.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  late Future<void> _fetchBookingsFuture;

  @override
  void initState() {
    super.initState();
    // Déclenche la récupération initiale des réservations
    _fetchBookingsFuture =
        Provider.of<BookingProvider>(context, listen: false).fetchUserBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Réservations'),
      ),
      body: FutureBuilder(
        future: _fetchBookingsFuture,
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          return Consumer<BookingProvider>(
            builder: (ctx, bookingProvider, _) {
              // Gestion des erreurs
              if (bookingProvider.errorMessage != null) {
                return Center(
                  child: Text(
                    'Erreur : ${bookingProvider.errorMessage}',
                    style: const TextStyle(fontSize: 16, color: Colors.red),
                  ),
                );
              }

              // Si aucune réservation
              if (bookingProvider.userBookings.isEmpty) {
                return const Center(
                  child: Text(
                    'Vous n\'avez encore aucune réservation.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                );
              }

              // Liste des réservations avec pull-to-refresh
              return RefreshIndicator(
                onRefresh: () => bookingProvider.fetchUserBookings(),
                child: ListView.builder(
                  itemCount: bookingProvider.userBookings.length,
                  itemBuilder: (ctx, index) {
                    final Booking booking = bookingProvider.userBookings[index];
                    final Trip trip = booking.trip;

                    return TripBookingCard(
                      trip: trip,
                      booking: booking,
                      onTap: () {
                        // Navigation vers l'écran détails
                        Navigator.of(context).pushNamed(
                          '/trip-details',
                          arguments: trip,
                        );
                      },
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
