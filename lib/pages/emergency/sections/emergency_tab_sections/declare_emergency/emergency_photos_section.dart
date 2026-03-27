import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/widgets/common_card.dart';

class EmergencyPhotosSection extends StatelessWidget {
  const EmergencyPhotosSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "EMERGENCY PHOTOS",
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            CommonCard(
              child: Icon(
                Icons.camera_alt,
                size: 36,
                semanticLabel: "Capture photo with camera",
              ),
            ),
            const SizedBox(width: 8),
            CommonCard(
              child: Icon(
                Icons.file_upload_outlined,
                size: 36,
                semanticLabel: "Upload photo from gallery",
              ),
            ),
          ],
        ),
      ],
    );
  }
}
