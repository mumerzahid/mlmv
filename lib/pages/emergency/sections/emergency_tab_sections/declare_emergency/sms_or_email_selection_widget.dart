import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/common_app_checkbox.dart';

class SmsOrEmailSelectionWidget extends StatelessWidget {
  final String text;
  final String semanticLabel;
  final bool value;
  final ValueChanged<bool?> onChanged;

  const SmsOrEmailSelectionWidget({
    super.key,
    required this.text,
    required this.semanticLabel,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.maxFinite,
      padding: const EdgeInsets.symmetric(
        vertical: 8,
        horizontal: 16,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: AppTheme.emergencyPlanColor.withValues(alpha: 0.05),
        border: Border.all(
          color: AppTheme.emergencyPlanColor,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          CommonAppCheckbox(
            value: value,
            onChanged: onChanged,
            semanticLabel: semanticLabel,
            activeColor: AppTheme.emergencyPlanColor,
            checkColor: Colors.white,
          ),
        ],
      ),
    );
  }
}
