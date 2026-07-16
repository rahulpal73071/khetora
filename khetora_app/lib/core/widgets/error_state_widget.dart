import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'primary_button.dart';

/// Shown when a network/API call fails - always paired with a Retry action
/// per the spec's global error-handling requirement.
class ErrorStateWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorStateWidget({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 72, color: AppColors.error),
            const SizedBox(height: 20),
            Text(message, style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            SizedBox(width: 180, child: PrimaryButton(label: 'Retry', icon: Icons.refresh, onPressed: onRetry)),
          ],
        ),
      ),
    );
  }
}
