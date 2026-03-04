import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A Scaffold with a gradient header that sizes itself to its content,
/// then fades into the page body. No fixed heights — works on all devices.
class GradientScaffold extends StatelessWidget {
  final Widget headerContent;
  final Widget body;

  const GradientScaffold({
    super.key,
    required this.headerContent,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Gradient header — intrinsic height, SafeArea handles status bar
          DecoratedBox(
            decoration: const BoxDecoration(gradient: AppColors.gradient),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  headerContent,
                  // Soft fade into surface at the bottom edge
                  SizedBox(
                    height: 24,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Theme.of(context).colorScheme.surface.withValues(alpha: 0.6),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
