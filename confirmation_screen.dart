import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/sitter.dart';

class ConfirmationScreen extends StatelessWidget {
  final Sitter sitter;
  final DateTime date;
  final String startTime;

  const ConfirmationScreen({super.key, required this.sitter, required this.date, required this.startTime});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(color: AppColors.sageDeep.withOpacity(0.15), shape: BoxShape.circle),
                child: const Icon(Icons.check_circle_rounded, size: 42, color: AppColors.sageDeep),
              ),
              const SizedBox(height: 22),
              Text('Booking confirmed', style: AppTextStyles.display(size: 24), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                '${sitter.name} will arrive on ${date.month}/${date.day} at $startTime. '
                "You'll get a reminder an hour before.",
                textAlign: TextAlign.center,
                style: AppTextStyles.body(size: 14, weight: FontWeight.w500, color: AppColors.inkSoft),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                  child: const Text('Back to Home'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
