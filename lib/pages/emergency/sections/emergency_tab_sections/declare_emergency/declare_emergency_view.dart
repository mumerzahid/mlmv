import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/declare_emergency/alert_message_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/declare_emergency/declare_emergency_header.dart';


class DeclareEmergencyView extends HookConsumerWidget {
  const DeclareEmergencyView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {


    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Header
            const DeclareEmergencyHeader(),
            const Divider(),
            const SizedBox(height: 16),
            /// Alert Message Section
            const AlertMessageSection(),

          ],
        ),
      ),
    );
  }
}
