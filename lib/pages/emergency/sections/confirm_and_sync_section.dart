import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class ConfirmAndSyncSection extends StatelessWidget {
  const ConfirmAndSyncSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.maxFinite,
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.emergencyPlanColor,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text("CONFIRM & SYNC ALL DATA"),
      ),
    );
  }
}
