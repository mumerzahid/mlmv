import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/common_elevated_button.dart';

class ConfirmAndSyncSection extends StatelessWidget {
  const ConfirmAndSyncSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.maxFinite,
      child: CommonElevatedButton(
        onPressed: (){},
        label: context.l10n.emergency_plan_confirm_sync,
        backgroundColor: AppTheme.emergencyPlanColor,
        foregroundColor: Colors.black,
        borderRadius: 12,
      ),
    );
  }
}
