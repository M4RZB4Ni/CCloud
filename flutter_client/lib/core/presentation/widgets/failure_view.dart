import 'package:ccloud_client/core/domain/enums/failure.dart';
import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

class FailureView extends StatelessWidget {
  const FailureView({super.key, required this.failure, required this.onRetry});

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final message = switch (failure) {
      Failure.invalidData => 'The response could not be read.',
      Failure.unavailable => 'The service is unavailable.',
      Failure.unsupported => 'This action is unavailable on this device.',
    };
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            if (failure != Failure.unsupported) ...[
              const SizedBox(height: AppSpacing.gap),
              FilledButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}
