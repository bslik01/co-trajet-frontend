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

class _HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
  Future<void>? _refreshFuture;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _refreshFuture ??= _refresh();
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    await Provider.of<TripProvider>(context, listen: false).fetchTrips();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RefreshIndicator(
      onRefresh: _refresh,
      child: Consumer<AuthProvider>(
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
            body: FutureBuilder(
              future: _refreshFuture ?? _refresh(),
              builder: (context, snapshot) {
                return Consumer<TripProvider>(
                  builder: (ctx, tripProvider, _) {
                    if (snapshot.connectionState == ConnectionState.waiting || tripProvider.isLoading) {
                      return Center(child: CircularProgressIndicator());
                    }

                    if (tripProvider.errorMessage != null) {
                      return Center(child: Text(tripProvider.errorMessage!));
                    }

                    if (tripProvider.trips.isEmpty) {
                      return Center(
                        child: SingleChildScrollView(
                          physics: AlwaysScrollableScrollPhysics(),
                          child: Center(child: Text('Aucun trajet disponible pour le moment.')),
                        ),
                      );
                    }

                    return ListView.builder(
                      physics: AlwaysScrollableScrollPhysics(),
                      itemCount: tripProvider.trips.length,
                      itemBuilder: (ctx, index) => TripCard(trip: tripProvider.trips[index]),
                    );
                  },
                );
              },
            ),
            floatingActionButton: isChauffeur
                ? FloatingActionButton(
                    onPressed: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(builder: (ctx) => CreateTripScreen()),
                      );
                      if (mounted) {
                        setState(() {
                          _refreshFuture = _refresh();
                        });
                      }
                    },
                    child: Icon(Icons.add),
                    tooltip: 'Publier un trajet',
                  )
                : null,
          );
        },
      ),
    );
  }
}