import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/emergency_live_chat_section.dart';

/// Shown to supporters who were added to an active emergency group room.
class SupporterLiveEmergencyView extends ConsumerWidget {
  const SupporterLiveEmergencyView({
    super.key,
    required this.sessionId,
    this.readOnly = false,
  });

  final String sessionId;
  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.emergency, color: Colors.red.shade700),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'You were added to a live emergency group chat. '
                  'Coordinate with the person in need below.',
                  style: TextStyle(
                    color: Colors.red.shade900,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        EmergencyLiveChatSection(
          sessionId: sessionId,
          readOnly: readOnly,
          showLocationButton: false,
        ),
      ],
    );
  }
}
