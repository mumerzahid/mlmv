import 'package:flutter/material.dart';

class CommonCard extends StatelessWidget {
  final Widget child;
  const CommonCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
      child: child,
    );
  }
}
