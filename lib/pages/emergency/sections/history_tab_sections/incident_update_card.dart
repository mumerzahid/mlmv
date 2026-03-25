import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/common_elevated_button.dart';

class IncidentUpdateCard extends StatelessWidget {
  const IncidentUpdateCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.red,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              Text(
                "INCIDENT",
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.red,
                    ),
              ),
              const SizedBox(height: 8),
              Text("House Fire", style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
          Row(
            children: [
              CommonElevatedButton(
                verticalPadding: 8,
                label: "UPDATE",
                backgroundColor: Color(0xff003366),
                foregroundColor: Colors.white,
                borderRadius: 12,
                onPressed: () {},
              ),
              const SizedBox(width: 8),
              CommonElevatedButton(
                verticalPadding: 8,
                label: "I AM SAFE",
                backgroundColor: AppTheme.emergencyPlanColor,
                foregroundColor: Colors.black,
                borderRadius: 12,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
