import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/util/images.dart';

class IncidentLogEmptyView extends StatelessWidget {
  const IncidentLogEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: SvgPicture.asset(
            AppImages.incidentLogEmptyIcon,
            semanticsLabel: context.l10n.emergency_log_empty_icon_semantics,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            context.l10n.emergency_log_empty_title,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isDarkMode ? Color(0xff4A5568) : Color(0xffA0AEC0),
                ),
          ),
        ),
        const SizedBox(height: 32),
        const Divider(),
        const SizedBox(height: 32),
        Text(
          context.l10n.emergency_history_log_title,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.emergency_no_history_yet,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: isDarkMode ? Color(0xff4A5568) : Color(0xffA0AEC0),
          ),
        ),
      ],
    );
  }
}
