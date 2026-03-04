import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A Scaffold with a gradient header that fades into the page background.
/// The [headerContent] is rendered on top of the gradient (title, subtitle, actions).
/// The [body] sits below the header on the plain surface.
class GradientScaffold extends StatelessWidget {
  final Widget headerContent;
  final Widget body;
  final double headerHeight;

  const GradientScaffold({
    super.key,
    required this.headerContent,
    required this.body,
    this.headerHeight = 160,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Stack(
        children: [
          // Gradient header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: headerHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: AppColors.gradient),
            ),
          ),
          // Soft fade at the bottom of the gradient into surface
          Positioned(
            top: headerHeight - 32,
            left: 0,
            right: 0,
            height: 48,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Theme.of(context).colorScheme.surface,
                  ],
                ),
              ),
            ),
          ),
          // Content
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: headerHeight - MediaQuery.of(context).padding.top,
                  child: headerContent,
                ),
                Expanded(child: body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
