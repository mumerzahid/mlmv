import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:peer_support_mlmv/main.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class FocusHighlightOverlay extends HookWidget {
  const FocusHighlightOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final focusManager = useListenable(FocusManager.instance);

    final focusMode = useState<FocusHighlightMode>(focusManager.highlightMode);

    focusManager.addHighlightModeListener((value) {
      focusMode.value = value;
    });

    if (focusMode.value == FocusHighlightMode.touch) return const SizedBox();

    final rect = useValueListenable(focusRect);

    if (rect == null) {
      return const SizedBox();
    }

    final inflated = rect.inflate(10.0);

    return Positioned(
      left: inflated.left,
      top: inflated.top,
      width: inflated.width,
      height: inflated.height,
      child: IgnorePointer(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4.0),
            border: Border.all(
              color: context.theme.colorScheme.primary,
              width: 2,
            ),
          ),
        ),
      ),
    );
  }
}
