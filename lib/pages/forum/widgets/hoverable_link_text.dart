import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HoverableLinkText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final Color? linkColor;
  final Color? hoveredLinkColor;

  const HoverableLinkText({
    super.key,
    required this.text,
    this.style,
    this.linkColor,
    this.hoveredLinkColor,
  });

  @override
  State<HoverableLinkText> createState() => _HoverableLinkTextState();
}

class _HoverableLinkTextState extends State<HoverableLinkText> {
  // We track the index of the specific link being hovered
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      _buildTextSpan(),
      style: widget.style,
    );
  }

  TextSpan _buildTextSpan() {
    final List<InlineSpan> spans = [];

    // Regex to find URLs (matches www. and http/s)
    final RegExp urlRegExp = RegExp(
      r'((https?:www\.)|(https?:\/\/)|(www\.))[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9]{1,6}(\/[-a-zA-Z0-9()@:%_\+.~#?&\/=]*)?',
      caseSensitive: false,
    );

    int start = 0;
    int linkIndex = 0; // Used to identify unique links

    // Find all matches
    for (final Match match in urlRegExp.allMatches(widget.text)) {
      // 1. Add normal text before the link
      if (match.start > start) {
        spans.add(TextSpan(text: widget.text.substring(start, match.start)));
      }

      final String url = match.group(0)!;
      final int currentLoopIndex = linkIndex; // Capture index for closure

      // Determine colors
      final defaultLinkColor = widget.linkColor ?? Colors.blue[500];
      final activeLinkColor = widget.hoveredLinkColor ?? Colors.blue[300];

      // 2. Add the interactive link TextSpan
      spans.add(
        TextSpan(
          text: url,
          style: TextStyle(
            color: _hoveredIndex == currentLoopIndex
                ? activeLinkColor
                : defaultLinkColor,
            // Check if this specific index is hovered
            decoration: _hoveredIndex == currentLoopIndex
                ? TextDecoration.underline
                : TextDecoration.none,
            decorationColor: activeLinkColor,
          ),
          // Changes cursor to clickable hand
          mouseCursor: SystemMouseCursors.click,
          // Updates state to trigger underline
          onEnter: (_) => setState(() => _hoveredIndex = currentLoopIndex),
          onExit: (_) => setState(() => _hoveredIndex = null),
          // Handles the click
          recognizer: TapGestureRecognizer()
            ..onTap = () async {
              final Uri uri = Uri.parse(
                url.startsWith('http') ? url : 'https://$url',
              );
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri);
              }
            },
        ),
      );

      start = match.end;
      linkIndex++;
    }

    // 3. Add remaining text
    if (start < widget.text.length) {
      spans.add(TextSpan(text: widget.text.substring(start)));
    }

    return TextSpan(children: spans);
  }
}
