import 'package:flutter/material.dart';

import '../responsive/responsive_layout.dart';
import '../theme/app_spacing.dart';

class ContentFrame extends StatelessWidget {
  const ContentFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveLayout.horizontalInset(
                constraints.maxWidth,
              ),
              vertical: AppSpacing.inset,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
