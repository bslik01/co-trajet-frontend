import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/trip_provider.dart';
import '../../widgets/mytrip_card.dart';

class ProfileScreen extends StatefulWidget {
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      _isInit = true;
      // Schedule the fetch for after the build phase
      Future.microtask(() {
        if (!mounted) return;
        Provider.of<TripProvider>(context, listen: false).fetchMyTrips();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user!;

    return Scaffold(
      appBar: AppBar(title: Text('Mon Profil')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user.nom, style: Theme.of(context).textTheme.headlineSmall),
              SizedBox(height: 8),
              Text(user.email, style: Theme.of(context).textTheme.titleMedium),
              SizedBox(height: 16),
              Chip(
                label: Text(user.role == 'chauffeur' ? 'Chauffeur' : user.role == 'passager' ? 'Passager' : 'Administrateur'),
                backgroundColor: user.role == 'chauffeur' ? Colors.teal[100] : Colors.grey[200],
              ),
              Divider(height: 40),
              if (user.role == 'chauffeur' && user.isChauffeurVerified)
                _buildMyTripsSection()
              else if (user.role == 'passager' && user.chauffeurRequestStatus != 'none')
                _buildDriverStatusSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMyTripsSection() {
    return Consumer<TripProvider>(
      builder: (ctx, tripProvider, _) {
        if (tripProvider.isLoading) {
          return Center(child: CircularProgressIndicator());
        }

        if (tripProvider.myTrips.isEmpty) {
          return Center(child: Text('Vous n\'avez pas encore de trajets.'));
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: tripProvider.myTrips.length,
          itemBuilder: (ctx, i) => MyTripCard(trip: tripProvider.myTrips[i]),
        );
      },
    );
  }

  Widget _buildDriverStatusSection(BuildContext context) {
    final status = Provider.of<AuthProvider>(context, listen: false).user!.chauffeurRequestStatus;
    switch (status) {
      case 'pending':
        return Text('Statut Chauffeur : Demande en cours de validation.');
      case 'rejected':
        return Text('Statut Chauffeur : Votre dernière demande a été rejetée.');
      default:
        return Text('Statut Chauffeur : Vous n\'êtes pas encore chauffeur.');
    }
  }
}
