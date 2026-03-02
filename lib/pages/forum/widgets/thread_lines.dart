import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/forum/model/response.dart';
import 'package:peer_support_mlmv/pages/forum/model/showcase.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/showcase_wrapper.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class ThreadLineRenderer {
  // Core measurements
  static const double lineWidth = 2.0;
  static const double indentStep = 32.0;
  static const double buttonSize = 32.0;
  static const double loadingIndicatorSize = 18.0;

  // Reply area
  static const double textFieldHeight = 96.0;
  static const double submitAreaHeight = 48.0;
  static const double replyFieldOuterVerticalPadding = 16.0;
  static const double replyAreaHeight =
      textFieldHeight + submitAreaHeight + replyFieldOuterVerticalPadding;

  // Base size
  static const double avatarSize = 32.0;
  static double get contentOffset => (-1 / 2) * avatarSize + 16;

  // Line positioning with exact linear formulas
  static double get curvedLineTop => (3 / 8) * avatarSize - 3;
  static double get lastResponseHeight => (3 / 8) * avatarSize - 1;
  static double get childrenLineTop => (7 / 8) * avatarSize + 1.5;
  static double get childrenLineLeft =>
      (1 / 2) * avatarSize + (contentOffset - 1);
  static double get toggleLineLeft =>
      (1 / 2) * avatarSize + (contentOffset - 1);
  static const double toggleLineBreak = 26;
  static const double lineOffsetAdjustment = 17.0;

  // Curved line dimensions
  static double get curvedLineWidth => (-1 / 2) * avatarSize + 33.5;
  static const double curvedLineHeight = 16.0;

  static List<Widget> buildVerticalLines(
    BuildContext context,
    int depth,
    List<bool> ancestorIsLastResponse,
    bool isLastResponse,
  ) {
    return List.generate(
      depth + 1,
      (index) => _buildVerticalLine(
        context,
        index * indentStep - lineOffsetAdjustment,
        index,
        depth,
        ancestorIsLastResponse,
        isLastResponse,
      ),
    );
  }

  static Widget _buildVerticalLine(
    BuildContext context,
    double left,
    int lineDepth,
    int totalDepth,
    List<bool> ancestorIsLastResponse,
    bool isLastResponse,
  ) {
    if (lineDepth < ancestorIsLastResponse.length &&
        ancestorIsLastResponse[lineDepth]) {
      return const SizedBox.shrink();
    }

    if (lineDepth == totalDepth && isLastResponse) {
      return Positioned(
        left: left,
        top: -1,
        height: lastResponseHeight - 6,
        child: Container(
          width: lineWidth,
          color: Theme.of(context).colorScheme.tertiary,
        ),
      );
    }

    if (lineDepth > 0) {
      return Positioned(
        left: left,
        top: -1,
        bottom: 0,
        child: Container(
          width: lineWidth,
          color: Theme.of(context).colorScheme.tertiary,
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  static Widget buildIndentLine(BuildContext context, int depth) {
    return Positioned(
      left: lineWidth + depth * indentStep - lineOffsetAdjustment - 1,
      top: curvedLineTop - 6,
      child: CustomPaint(
        size: Size(curvedLineWidth + 2, curvedLineHeight * 2),
        painter: _CurvedLinePainter(
          color: Theme.of(context).colorScheme.tertiary,
        ),
      ),
    );
  }

  static Widget buildChildrenLine(BuildContext context) {
    return Positioned(
      left: childrenLineLeft,
      top: childrenLineTop,
      bottom: 0,
      child: Container(
        width: lineWidth,
        color: Theme.of(context).colorScheme.tertiary,
      ),
    );
  }

  static Widget buildToggleRepliesButton(
    BuildContext context, {
    WidgetRef? ref,
    required bool isEffectivelyExpanded,
    required Response response,
    required VoidCallback onToggle,
    required bool isReplying,
    required bool isInShowcase,
  }) {
    final bool isLoading = isEffectivelyExpanded &&
        response.hasChildren &&
        response.replies.isEmpty;

    Widget buttonOrLoaderWidget;

    if (isLoading) {
      buttonOrLoaderWidget = SizedBox(
        // Outer SizedBox defines the horizontal space the loader should occupy (like the button)
        width: buttonSize,
        child: Center(
          // Center the actual indicator within the available space
          child: SizedBox(
            // Inner SizedBox defines the ACTUAL square size of the indicator
            width: loadingIndicatorSize,
            height: loadingIndicatorSize,
            child: CircularProgressIndicator(
              strokeWidth: 2.0, // Keep stroke thin
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context)
                    .colorScheme
                    .onTertiary, // Match button icon color
              ),
              backgroundColor: Theme.of(context).colorScheme.tertiary,
            ),
          ),
        ),
      );
    } else {
      buttonOrLoaderWidget = ButtonSemantics(
        label: isEffectivelyExpanded
            ? context.l10n.toggle_replies_hide_label
            : context.l10n.toggle_replies_show_label,
        action: isEffectivelyExpanded
            ? context.l10n.toggle_replies_hide_action
            : context.l10n.toggle_replies_show_action,
        onTap: onToggle,
        child: SizedBox(
          width: buttonSize,
          height: buttonSize,
          child: IconButton(
            style: IconButton.styleFrom(
              shape: const CircleBorder(),
            ),
            icon: Icon(
              isEffectivelyExpanded
                  ? Icons.remove_circle_outline
                  : Icons.add_circle_outline,
              color: context.theme.colorScheme.onTertiary,
            ),
            onPressed: onToggle,
            splashRadius: 18,
            padding: EdgeInsets.zero,
            tooltip: isEffectivelyExpanded
                ? context.l10n.toggle_replies_hide_action
                : context.l10n.toggle_replies_show_action,
          ),
        ),
      );
    }

    final stackContent = Stack(
      clipBehavior: Clip.none,
      children: [
        buttonOrLoaderWidget,

        // --- Line segment above the button/loader ---
        // Connects down TO the top-center of the button/loader space
        Positioned(
          left: toggleLineLeft,
          top: -1,
          bottom:
              toggleLineBreak, // Stops where the button/loader space starts vertically
          child: Container(
            width: lineWidth,
            color: Theme.of(context).colorScheme.tertiary,
          ),
        ),

        // --- Line segment below the button (IF LOADED) ---
        // Connects down FROM the bottom-center of the button space
        // Only shown when NOT loading AND expanded
        if (isEffectivelyExpanded && response.replies.isNotEmpty)
          Positioned(
            left: toggleLineLeft,
            top:
                toggleLineBreak, // Starts where the button/loader space ends vertically
            bottom: (isReplying ? -replyAreaHeight : 0) - 1,
            child: Container(
              width: lineWidth,
              color: Theme.of(context).colorScheme.tertiary,
            ),
          ),
      ],
    );

    // Apply showcase wrapping
    return !isInShowcase
        ? stackContent
        : wrapWithShowcase(
            context: context,
            ref: ref,
            showcaseKey: responseExpansionKey,
            title: 'View Replies',
            description: 'Click here to view replies to this response',
            targetShapeBorder: const CircleBorder(),
            child: stackContent,
          );
  }
}

class _CurvedLinePainter extends CustomPainter {
  final Color color;

  _CurvedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(size.width, size.height / 2);

    path.quadraticBezierTo(0, size.height / 2, 0, 0);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
