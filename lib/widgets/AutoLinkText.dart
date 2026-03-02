import 'package:flutter/material.dart';
import 'package:selectable_autolink_text/selectable_autolink_text.dart';
import 'package:url_launcher/url_launcher.dart';

class AutoLinkText extends StatelessWidget {
  const AutoLinkText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return SelectableAutoLinkText(
      text,
      linkStyle: const TextStyle(color: Colors.blueAccent),
      style: style,
      onTap: _launchUrl,
    );
  }
}

Future<bool> _launchUrl(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    return await launchUrl(uri);
  } else {
    return false;
  }
}

// Future _share(String text, [String? subject]) async {
//   try {
//     return await Share.share(text, subject: subject);
//   } on MissingPluginException catch (e) {
//     debugPrint("😡 $e");
//   }
// }
