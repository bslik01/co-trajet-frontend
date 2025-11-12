// lib/screens/user/payment_summary_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/payment_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/payment_card.dart';
import '../../widgets/stat_card.dart';

class PaymentSummaryScreen extends StatefulWidget {
  const PaymentSummaryScreen({super.key});

  @override
  State<PaymentSummaryScreen> createState() => _PaymentSummaryScreenState();
}

class _PaymentSummaryScreenState extends State<PaymentSummaryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() {
      Provider.of<PaymentProvider>(context, listen: false).fetchUserPaymentSummary();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Paiements'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'À Payer'),
            Tab(text: 'À Recevoir'),
          ],
        ),
      ),
      body: Consumer<PaymentProvider>(
        builder: (context, paymentProvider, _) {
          if (paymentProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final summary = paymentProvider.userPaymentSummary;
          if (summary == null) {
            return const Center(child: Text('Aucune donnée disponible'));
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildPassengerTab(summary),
              _buildDriverTab(summary),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPassengerTab(dynamic summary) {
    final stats = summary.asPassengerStats;
    final bookings = summary.asPassengerBookings;

    return RefreshIndicator(
      onRefresh: () async {
        await Provider.of<PaymentProvider>(context, listen: false).fetchUserPaymentSummary();
      },
      child: ListView(
        padding: const EdgeInsets.all(AppTheme.paddingM),
        children: [
          // Statistiques
          Row(
            children: [
              Expanded(
                child: CompactStatCard(
                  label: 'Total à payer',
                  value: '${stats.totalToPay.toStringAsFixed(0)} F',
                  icon: Icons.payment,
                  color: AppTheme.warningColor,
                ),
              ),
              const SizedBox(width: AppTheme.paddingM),
              Expanded(
                child: CompactStatCard(
                  label: 'Déjà payé',
                  value: '${stats.totalPaid.toStringAsFixed(0)} F',
                  icon: Icons.check_circle,
                  color: AppTheme.successColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.paddingL),

          // Liste des paiements
          Text(
            'Mes réservations (${bookings.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppTheme.paddingM),

          if (bookings.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(AppTheme.paddingXL),
                child: Text('Aucune réservation'),
              ),
            )
          else
            ...bookings.map((payment) => PaymentCard(payment: payment)),
        ],
      ),
    );
  }

  Widget _buildDriverTab(dynamic summary) {
    final stats = summary.asDriverStats;
    final bookings = summary.asDriverBookings;

    return RefreshIndicator(
      onRefresh: () async {
        await Provider.of<PaymentProvider>(context, listen: false).fetchUserPaymentSummary();
      },
      child: ListView(
        padding: const EdgeInsets.all(AppTheme.paddingM),
        children: [
          // Statistiques
          Row(
            children: [
              Expanded(
                child: CompactStatCard(
                  label: 'À recevoir',
                  value: '${stats.totalToPay.toStringAsFixed(0)} F',
                  icon: Icons.account_balance_wallet,
                  color: AppTheme.infoColor,
                ),
              ),
              const SizedBox(width: AppTheme.paddingM),
              Expanded(
                child: CompactStatCard(
                  label: 'Reçu',
                  value: '${stats.totalPaid.toStringAsFixed(0)} F',
                  icon: Icons.check_circle,
                  color: AppTheme.successColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.paddingL),

          // Liste des paiements
          Text(
            'Paiements de mes passagers (${bookings.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppTheme.paddingM),

          if (bookings.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(AppTheme.paddingXL),
                child: Text('Aucun paiement'),
              ),
            )
          else
            ...bookings.map((payment) => PaymentCard(payment: payment)),
        ],
      ),
    );
  }
}
