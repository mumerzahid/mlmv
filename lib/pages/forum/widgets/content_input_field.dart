import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/util/theme.dart';

enum InputMode {
  comment, // Top-level response to a post
  reply, // Response to another response
  edit, // Editing existing content
}

/// Generalized input field for creating comments, replies, and editing content
class ContentInputField extends StatefulWidget {
  final BuildContext context;
  final TextEditingController controller;
  final VoidCallback onSubmit;
  final InputMode mode;
  final FocusNode? focusNode;

  const ContentInputField({
    super.key,
    required this.context,
    required this.controller,
    required this.onSubmit,
    required this.mode,
    this.focusNode,
  });

  @override
  State<ContentInputField> createState() => _ContentInputFieldState();
}

class _ContentInputFieldState extends State<ContentInputField> {
  bool isHovering = false;

  String get buttonText {
    switch (widget.mode) {
      case InputMode.comment:
        return 'Comment';
      case InputMode.reply:
        return 'Reply';
      case InputMode.edit:
        return 'Save';
    }
  }

  String get hintText {
    switch (widget.mode) {
      case InputMode.comment:
        return 'Write a comment...';
      case InputMode.reply:
        return 'Write a reply...';
      case InputMode.edit:
        return 'Edit content...';
    }
  }

  // 1. NEW: Logic to determine the semantic hint for screen readers
  String get onTapHint {
    switch (widget.mode) {
      case InputMode.comment:
        return 'Post the comment';
      case InputMode.reply:
        return 'Post the reply';
      case InputMode.edit:
        return 'Save the changes';
    }
  }

  @override
  Widget build(BuildContext context) {
    final hoverColor = widget.context.theme.colorScheme.shadow;
    final defaultColor =
        widget.context.theme.colorScheme.surfaceTint.withOpacity(0.5);
    const borderRadius = 12.0;

    return MouseRegion(
      onEnter: (_) => setState(() => isHovering = true),
      onExit: (_) => setState(() => isHovering = false),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(borderRadius),
              topRight: Radius.circular(borderRadius),
            ),
            child: Stack(
              children: [
                SizedBox(
                  height: 96,
                  child: TextField(
                    focusNode: widget.focusNode,
                    controller: widget.controller,
                    decoration: InputDecoration(
                      labelText: hintText,
                      hintText: hintText,
                      contentPadding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                      hoverColor: Colors.transparent,
                      fillColor: defaultColor,
                      filled: true,
                      enabledBorder: const OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(borderRadius),
                          topRight: Radius.circular(borderRadius),
                        ),
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(borderRadius),
                          topRight: Radius.circular(borderRadius),
                        ),
                      ),
                    ),
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                  ),
                ),
                if (isHovering)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        color: hoverColor,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(borderRadius),
              bottomRight: Radius.circular(borderRadius),
            ),
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: defaultColor,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(borderRadius),
                      bottomRight: Radius.circular(borderRadius),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(88, 48),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(borderRadius),
                          ),
                          elevation: 0,
                        ),
                        onPressed: widget.onSubmit,
                        child: Semantics(
                          onTapHint: onTapHint,
                          child: Text(
                            buttonText,
                            style: TextStyle(
                              color: widget.context.theme.colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (isHovering)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        color: hoverColor,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
