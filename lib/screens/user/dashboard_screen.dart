// lib/screens/user/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/trip_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/status_chip.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;

  List<dynamic> _reservations = [];
  List<dynamic> _publishedTrips = [];
  Map<String, dynamic> _history = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    final tripProvider = Provider.of<TripProvider>(context, listen: false);
    
    final results = await Future.wait([
      tripProvider.getMyReservations(),
      tripProvider.getMyPublishedTrips(),
      tripProvider.getMyHistory(),
    ]);

    setState(() {
      _reservations = results[0] as List;
      _publishedTrips = results[1] as List;
      _history = results[2] as Map<String, dynamic>;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Tableau de Bord'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Mes Voyages'),
            Tab(text: 'Mes Annonces'),
            Tab(text: 'Historique'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildReservationsTab(),
                _buildPublishedTripsTab(),
                _buildHistoryTab(),
              ],
            ),
    );
  }

  Widget _buildReservationsTab() {
    if (_reservations.isEmpty) {
      return _buildEmptyState(
        icon: Icons.luggage,
        title: 'Aucune réservation',
        subtitle: 'Recherchez un trajet pour commencer',
        actionLabel: 'Rechercher',
        onAction: () => Navigator.of(context).pushNamed('/home'),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.paddingM),
        itemCount: _reservations.length,
        itemBuilder: (context, index) {
          final booking = _reservations[index];
          return _buildReservationCard(booking);
        },
      ),
    );
  }

  Widget _buildPublishedTripsTab() {
    if (_publishedTrips.isEmpty) {
      return _buildEmptyState(
        icon: Icons.add_road,
        title: 'Aucun trajet publié',
        subtitle: 'Publiez votre premier trajet',
        actionLabel: 'Publier',
        onAction: () => Navigator.of(context).pushNamed('/create-trip'),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.paddingM),
        itemCount: _publishedTrips.length,
        itemBuilder: (context, index) {
          final trip = _publishedTrips[index];
          return _buildPublishedTripCard(trip);
        },
      ),
    );
  }

  Widget _buildHistoryTab() {
    final asDriver = _history['asDriver'] as List? ?? [];
    final asPassenger = _history['asPassenger'] as List? ?? [];
    final allHistory = [...asDriver, ...asPassenger];

    if (allHistory.isEmpty) {
      return _buildEmptyState(
        icon: Icons.history,
        title: 'Aucun historique',
        subtitle: 'Vos trajets passés apparaîtront ici',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.paddingM),
      itemCount: allHistory.length,
      itemBuilder: (context, index) {
        final item = allHistory[index];
        return _buildHistoryCard(item);
      },
    );
  }

  Widget _buildReservationCard(dynamic booking) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.paddingM),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${booking['trip']?['from'] ?? 'N/A'} → ${booking['trip']?['to'] ?? 'N/A'}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                StatusChip(status: booking['status'] ?? 'en_attente'),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              DateFormat('dd MMMM yyyy', 'fr_FR').format(
                DateTime.parse(booking['trip']?['date'] ?? DateTime.now().toIso8601String()),
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${booking['seatsBooked'] ?? 1} place(s)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  '${booking['totalPrice']?.toStringAsFixed(0) ?? '0'} FCFA',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPublishedTripCard(dynamic trip) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.paddingM),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${trip['villeDepart'] ?? 'N/A'} → ${trip['villeArrivee'] ?? 'N/A'}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              DateFormat('dd MMMM yyyy', 'fr_FR').format(
                DateTime.parse(trip['dateDepart'] ?? DateTime.now().toIso8601String()),
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${trip['placesDisponibles'] ?? 0} places disponibles',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  '${trip['bookingsCount'] ?? 0} réservation(s)',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.successColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard(dynamic item) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.paddingM),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.textSecondary.withOpacity(0.2),
          child: const Icon(Icons.history, color: AppTheme.textSecondary),
        ),
        title: Text('Trajet terminé'),
        subtitle: Text(
          DateFormat('dd MMM yyyy', 'fr_FR').format(DateTime.now()),
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.paddingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: AppTheme.textSecondary.withOpacity(0.5)),
            const SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add),
                label: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
