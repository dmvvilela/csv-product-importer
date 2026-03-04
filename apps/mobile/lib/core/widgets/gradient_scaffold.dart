import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

/// A Scaffold with a gradient header that sizes itself to its content.
/// No fixed heights — works on all devices.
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Gradient header — intrinsic height, SafeArea handles status bar
            DecoratedBox(
              decoration: const BoxDecoration(gradient: AppColors.gradient),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: headerContent,
                ),
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
