import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
            semanticsLabel: "Incident Log Empty Icon",
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            "INCIDENT LOG EMPTY",
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isDarkMode ? Color(0xff4A5568) : Color(0xffA0AEC0),
                ),
          ),
        ),
        const SizedBox(height: 32),
        const Divider(),
        const SizedBox(height: 32),
        Text(
          "Incident History Log",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "No history yet",
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: isDarkMode ? Color(0xff4A5568) : Color(0xffA0AEC0),
          ),
        ),
      ],
    );
  }
}
