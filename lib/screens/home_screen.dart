// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/trip_provider.dart';
import '../widgets/app_drawer.dart';
import '../widgets/trip_card.dart';
import 'trips/create_trip_screen.dart';
import '../main.dart'; // Import for routeObserver

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  bool _isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
    if (!_isInit) {
      _isInit = true;
      _loadData();
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    _loadData(); // Refresh when returning to this screen
  }

  void _loadData() {
    if (!mounted) return;
    Future.microtask(() {
      if (!mounted) return;
      final tripProvider = Provider.of<TripProvider>(context, listen: false);
      tripProvider.fetchTrips();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
        builder: (ctx, authProvider, _) {
          final isAuthenticated = authProvider.isAuthenticated && authProvider.user != null;
          final isChauffeur = isAuthenticated &&
              authProvider.user?.role == 'chauffeur' &&
              authProvider.user!.isChauffeurVerified;

          return Scaffold(
            drawer: AppDrawer(),
            appBar: AppBar(
              title: Text('Trajets Disponibles'),
              actions: [
                if (!isAuthenticated)
                  TextButton(
                    onPressed: () => Navigator.of(context).pushNamed('/login'),
                    child: Text('[ Se connecter ]', style: TextStyle(color: Colors.black,decoration: TextDecoration.underline)),
                  )
                else
                  IconButton(
                    icon: Icon(Icons.logout),
                    onPressed: () {
                      authProvider.logout(context);
                    },
                  )
              ],
            ),
            body: Consumer<TripProvider>(
              builder: (ctx, tripProvider, _) {
                if (tripProvider.isLoading) {
                  print("loading");
                  return Center(child: CircularProgressIndicator());
                }
                if (tripProvider.errorMessage != null) {
                  print("error");
                  return Center(child: Text(tripProvider.errorMessage!));
                }
                if (tripProvider.trips.isEmpty) {
                  print("empty");
                  return Center(
                      child: Text('Aucun trajet disponible pour le moment.'));
                }
                return ListView.builder(
                  itemCount: tripProvider.trips.length,
                  itemBuilder: (ctx, index) =>
                      TripCard(trip: tripProvider.trips[index]),
                );
              },
            ),
            floatingActionButton: isChauffeur
                ? FloatingActionButton(
              onPressed: () {
                // Naviguer vers l'écran de création de trajet
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (ctx) => CreateTripScreen()),
                );
              },
              child: Icon(Icons.add),
              tooltip: 'Publier un trajet',
            )
                : null, // Pas de bouton si l'utilisateur n'est pas un chauffeur vérifié
          );
        }
    );
  }
}