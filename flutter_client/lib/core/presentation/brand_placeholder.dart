import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'content_frame.dart';

class BrandPlaceholder extends StatelessWidget {
  const BrandPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const ContentFrame(
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_rounded,
                size: AppTokens.markSize,
                color: AppTokens.accent,
              ),
              SizedBox(width: AppTokens.gap),
              Text('CCloud', style: AppTokens.wordmark),
            ],
          ),
        ),
      ),
    );
  }
}
