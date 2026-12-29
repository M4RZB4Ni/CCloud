import 'package:flutter/material.dart';

import 'app_theme.dart';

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
              horizontal: AppTokens.horizontalInset(constraints.maxWidth),
              vertical: AppTokens.inset,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
