import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DeclareEmergencyHeader extends StatelessWidget {
  const DeclareEmergencyHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Declare Emergency",
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        IconButton(
          onPressed: () {
            context.pop();
          },
          icon: const Icon(Icons.close),
          tooltip: "Go back to emergency",
        ),
      ],
    );
  }
}
