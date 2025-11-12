// lib/widgets/status_chip.dart

import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';

class StatusChip extends StatelessWidget {
  final String status;
  final bool isSmall;

  const StatusChip({
    super.key,
    required this.status,
    this.isSmall = false,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getStatusConfig(status);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 8 : 12,
        vertical: isSmall ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: config.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        border: Border.all(
          color: config.color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            config.icon,
            size: isSmall ? 14 : 16,
            color: config.color,
          ),
          SizedBox(width: isSmall ? 4 : 6),
          Text(
            config.label,
            style: TextStyle(
              color: config.color,
              fontSize: isSmall ? 11 : 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  _StatusConfig _getStatusConfig(String status) {
    switch (status) {
      // Statuts de réservation
      case Constants.statusEnAttente:
        return _StatusConfig(
          label: 'En attente',
          color: AppTheme.warningColor,
          icon: Icons.schedule,
        );
      case Constants.statusConfirmee:
        return _StatusConfig(
          label: 'Confirmée',
          color: AppTheme.successColor,
          icon: Icons.check_circle,
        );
      case Constants.statusRefusee:
        return _StatusConfig(
          label: 'Refusée',
          color: AppTheme.errorColor,
          icon: Icons.cancel,
        );
      case Constants.statusAnnuleePassager:
      case Constants.statusAnnuleeConducteur:
        return _StatusConfig(
          label: 'Annulée',
          color: AppTheme.textSecondary,
          icon: Icons.block,
        );

      // Statuts de paiement
      case Constants.paymentStatusNonPaye:
        return _StatusConfig(
          label: 'Non payé',
          color: AppTheme.warningColor,
          icon: Icons.payment,
        );
      case Constants.paymentStatusPaye:
        return _StatusConfig(
          label: 'Payé',
          color: AppTheme.successColor,
          icon: Icons.check_circle,
        );

      // Statuts de trajet
      case Constants.tripStatusUpcoming:
        return _StatusConfig(
          label: 'À venir',
          color: AppTheme.infoColor,
          icon: Icons.upcoming,
        );
      case Constants.tripStatusCompleted:
        return _StatusConfig(
          label: 'Terminé',
          color: AppTheme.textSecondary,
          icon: Icons.done_all,
        );
      case Constants.tripStatusCancelled:
        return _StatusConfig(
          label: 'Annulé',
          color: AppTheme.errorColor,
          icon: Icons.cancel,
        );

      default:
        return _StatusConfig(
          label: status,
          color: AppTheme.textSecondary,
          icon: Icons.info,
        );
    }
  }
}

class _StatusConfig {
  final String label;
  final Color color;
  final IconData icon;

  _StatusConfig({
    required this.label,
    required this.color,
    required this.icon,
  });
}
