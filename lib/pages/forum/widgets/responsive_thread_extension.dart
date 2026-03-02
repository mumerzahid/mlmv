import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/forum/state/showcase.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/thread_lines.dart';

// Minimum width needed for depth 0
const double kBaseWidth = 292.0;

class ResponseExpansionState {
  final Map<String, bool> expansionStates;

  ResponseExpansionState({required this.expansionStates});

  ResponseExpansionState copyWith({
    Map<String, bool>? expansionStates,
  }) {
    return ResponseExpansionState(
      expansionStates: expansionStates ?? this.expansionStates,
    );
  }
}

// Notifier for managing response expansion state
class ResponseExpansionNotifier extends StateNotifier<ResponseExpansionState> {
  ResponseExpansionNotifier()
      : super(ResponseExpansionState(expansionStates: {}));

  ResponseExpansionNotifier.fromState(super.state);

  // Toggle expansion state for a response
  void toggleExpansion(String responseId) {
    final updatedExpansions = Map<String, bool>.from(state.expansionStates);
    updatedExpansions[responseId] = !state.isResponseExpanded(responseId);

    state = state.copyWith(expansionStates: updatedExpansions);
  }

  // Set expansion state for a response
  void setExpansion(String responseId, bool desiredExpansion) {
    final updatedExpansions = Map<String, bool>.from(state.expansionStates);
    updatedExpansions[responseId] = desiredExpansion;

    state = state.copyWith(expansionStates: updatedExpansions);
  }

  // Clear expansion state for a response
  void clearExpansion(String responseId) {
    final updatedExpansions = Map<String, bool>.from(state.expansionStates);
    updatedExpansions.remove(responseId);

    state = state.copyWith(expansionStates: updatedExpansions);
  }

  // Collapse all responses
  void collapseAll() {
    final allCollapsed = Map<String, bool>.fromEntries(
      state.expansionStates.entries.map((e) => MapEntry(e.key, false)),
    );

    state = state.copyWith(expansionStates: allCollapsed);
  }

  // Expand all responses
  void expandAll() {
    final allExpanded = Map<String, bool>.fromEntries(
      state.expansionStates.entries.map((e) => MapEntry(e.key, true)),
    );

    state = state.copyWith(expansionStates: allExpanded);
  }
}

// Provider to track desired expansion state of responses (what the user wants)
final desiredResponseExpansionProvider = showcaseResponseExpansionOverride;

// final desiredResponseExpansionProvider =
//     StateNotifierProvider<ResponseExpansionNotifier, ResponseExpansionState>(
//         (ref) {
//   return ResponseExpansionNotifier();
// });

// Provider that calculates actual display state based on available width
final effectiveExpansionProvider =
    Provider.family<bool, ResponseDisplayInput>((ref, input) {
  final desiredExpansion = ref
      .watch(desiredResponseExpansionProvider)
      .isResponseExpanded(input.responseId);

  // If the user doesn't want it expanded, it's definitely not displayed
  if (!desiredExpansion) return false;

  // Otherwise, check if we have enough screen space
  final requiredWidth =
      kBaseWidth + (input.childrenDepth * ThreadLineRenderer.indentStep);

  // Only display if we have enough width
  return input.availableWidth >= requiredWidth;
});

// Extension method for easier access to a specific response's expansion state
extension ResponseExpansionStateExtension on ResponseExpansionState {
  bool isResponseExpanded(String responseId) {
    return expansionStates[responseId] ?? false;
  }
}

/// Input data for responseDisplayStateProvider.
///
/// This class is used as a parameter for the family provider to determine
/// whether a response should be displayed based on its ID, depth, and
/// available width.
class ResponseDisplayInput {
  final String responseId;
  final int childrenDepth;
  final double availableWidth;

  const ResponseDisplayInput({
    required this.responseId,
    required this.childrenDepth,
    required this.availableWidth,
  });

  /// Implementing equality for proper caching in Riverpod providers
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ResponseDisplayInput &&
        other.responseId == responseId &&
        other.childrenDepth == childrenDepth &&
        other.availableWidth == availableWidth;
  }

  @override
  int get hashCode =>
      responseId.hashCode ^ childrenDepth.hashCode ^ availableWidth.hashCode;
}
