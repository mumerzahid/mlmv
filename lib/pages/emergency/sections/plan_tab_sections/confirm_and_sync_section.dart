import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/common_elevated_button.dart';
import 'package:peer_support_mlmv/widgets/constrained_action_button.dart';

class ConfirmAndSyncSection extends ConsumerWidget {
  const ConfirmAndSyncSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(emergencyPlanStateProvider);
    final syncStatus = uiState.syncStatus;


    return Column(
      children: [
        ConstrainedActionButton(
          child: CommonElevatedButton(
            onPressed: syncStatus == SyncStatus.syncing
                ? () {} // Disable by providing no-op while syncing
                : () => ref.read(emergencyPlanStateProvider.notifier).syncAll(),
            label: syncStatus == SyncStatus.syncing
                ? (context.l10n.profile_saving)
                : context.l10n.emergency_plan_confirm_sync,
            backgroundColor: AppTheme.emergencyPlanColor,
            foregroundColor: Colors.black,
            borderRadius: 12,
          ),
        ),
        if (syncStatus == SyncStatus.success)
           Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: Text(
              context.l10n.emergency_sync_successful,
              style:
                  TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
            ),
          ),
        if (syncStatus == SyncStatus.error)
           Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: Text(
              context.l10n.emergency_sync_failed,
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
      ],
    );
  }
}
