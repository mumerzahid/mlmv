import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:url_launcher/url_launcher.dart';

// ...existing code... (l10n util import removed because strings are inline here)
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/advice_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/incident_selector_section.dart';

class EmergencyPage extends HookWidget {
  const EmergencyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top instructions (improved layout)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Call 111 for emergency assistance.',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Then send your plan to your support people by declaring the appropriate emergency below.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),

            // Call button - prominent, full-width, error color to indicate emergency
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () async {
                  final uri = Uri(scheme: 'tel', path: '111');
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Could not place a call to 111')),
                    );
                  }
                },
                icon: const Icon(Icons.call),
                label: const Text('Call 111'),
              ),
            ),
            const SizedBox(height: 16),

            Text(
              context.l10n.emergency_i_need_help,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),

            /// Incident Selection Section
            const IncidentSelector(),
            const SizedBox(height: 16),

            /// Advice Section
            const AdviceSection(),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
