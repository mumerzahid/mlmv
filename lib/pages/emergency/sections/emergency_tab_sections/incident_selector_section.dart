import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class IncidentSelector extends ConsumerWidget {
  const IncidentSelector({super.key});

  static const List<String> _incidentTypes = [
    'House Fire',
    'Wildfire',
    'Flood',
    'Thunderstorm',
    'Tornado',
    'Earthquake',
    'Tsunami',
    'Hacking',
    'Heatwave',
    'Cold Exposure',
    'Power Outage',
    'Medical Emergency',
    'Threat',
    'Missing',
    'Other',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(emergencyPlanStateProvider);
    final selectedIncident = uiState.plan.selectedIncident;

    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - 8) / 2;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _incidentTypes.map((type) {
            final isSelected = selectedIncident == type;
            return SizedBox(
              width: itemWidth,
              child: _IncidentChip(
                label: type,
                isSelected: isSelected,
                onSelected: () {
                  ref
                      .read(emergencyPlanStateProvider.notifier)
                      .selectIncident(incident: type);
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _IncidentChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  const _IncidentChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: label,
      selected: isSelected,
      button: true,
      hint: isSelected ? 'Selected' : 'Tap to select',
      child: GestureDetector(
        onTap: onSelected,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.emergencyPlanColor
                : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? AppTheme.emergencyPlanColor
                  : theme.colorScheme.outline.withValues(alpha:0.2),
            ),
          ),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
