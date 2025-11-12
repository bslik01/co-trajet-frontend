// lib/screens/reviews/leave_review_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/review_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/rating_stars.dart';
import '../../widgets/gradient_button.dart';

class LeaveReviewScreen extends StatefulWidget {
  final String tripId;
  final String recipientId;
  final String recipientName;

  const LeaveReviewScreen({
    super.key,
    required this.tripId,
    required this.recipientId,
    required this.recipientName,
  });

  @override
  State<LeaveReviewScreen> createState() => _LeaveReviewScreenState();
}

class _LeaveReviewScreenState extends State<LeaveReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  int _rating = 0;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une note'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final reviewProvider = Provider.of<ReviewProvider>(context, listen: false);
    final success = await reviewProvider.createReview(
      tripId: widget.tripId,
      recipientId: widget.recipientId,
      rating: _rating,
      comment: _commentController.text.trim().isEmpty ? null : _commentController.text.trim(),
    );

    if (mounted) {
      setState(() => _isSubmitting = false);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Avis publié avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(reviewProvider.errorMessage ?? 'Erreur lors de la publication'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laisser un avis'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.paddingL),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // En-tête
              Container(
                padding: const EdgeInsets.all(AppTheme.paddingL),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(AppTheme.radiusL),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white,
                      child: Text(
                        widget.recipientName[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Évaluez votre trajet avec',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.recipientName,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTheme.paddingXL),

              // Sélection d'étoiles
              Text(
                'Votre note',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppTheme.paddingM),
              Center(
                child: InteractiveRatingStars(
                  initialRating: _rating,
                  onRatingChanged: (rating) {
                    setState(() => _rating = rating);
                  },
                  size: 48,
                ),
              ),

              const SizedBox(height: AppTheme.paddingXL),

              // Commentaire
              Text(
                'Votre commentaire (optionnel)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppTheme.paddingM),
              TextFormField(
                controller: _commentController,
                maxLines: 5,
                maxLength: 500,
                decoration: const InputDecoration(
                  hintText: 'Partagez votre expérience pour aider la communauté...',
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value != null && value.length > 500) {
                    return 'Le commentaire ne peut pas dépasser 500 caractères';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppTheme.paddingXL),

              // Bouton de soumission
              GradientButton(
                text: 'Publier mon avis',
                onPressed: _submitReview,
                isLoading: _isSubmitting,
                icon: Icons.send,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
