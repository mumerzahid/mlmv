// expansion_provider.dart
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/forum/state/showcase.dart';

// Define a state class for comments expansion
class PostExpansionState {
  final Map<String, bool> expansionStates;

  PostExpansionState({required this.expansionStates});

  PostExpansionState copyWith({
    Map<String, bool>? expansionStates,
  }) {
    return PostExpansionState(
      expansionStates: expansionStates ?? this.expansionStates,
    );
  }
}

// Define a notifier to manage comment expansion states
class PostExpansionNotifier extends StateNotifier<PostExpansionState> {
  PostExpansionNotifier() : super(PostExpansionState(expansionStates: {}));

  PostExpansionNotifier.fromState(super.state);

  // Toggle expansion state for a specific post
  void toggleExpansion(String postId) {
    final updatedExpansions = Map<String, bool>.from(state.expansionStates);
    updatedExpansions[postId] = !state.isPostExpanded(postId);

    state = state.copyWith(expansionStates: updatedExpansions);
  }

  // Set expansion state for a specific post
  void setExpansion(String postId, bool desiredExpansion) {
    final updatedExpansions = Map<String, bool>.from(state.expansionStates);
    updatedExpansions[postId] = desiredExpansion;

    state = state.copyWith(expansionStates: updatedExpansions);
  }

  void clearExpansion(String postId) {
    final updatedExpansions = Map<String, bool>.from(state.expansionStates);
    updatedExpansions.remove(postId);

    state = state.copyWith(expansionStates: updatedExpansions);
  }

  // Collapse all posts
  void collapseAll() {
    final allCollapsed = Map<String, bool>.fromEntries(
      state.expansionStates.entries.map((e) => MapEntry(e.key, false)),
    );

    state = state.copyWith(expansionStates: allCollapsed);
  }

  // Expand all posts
  void expandAll() {
    final allExpanded = Map<String, bool>.fromEntries(
      state.expansionStates.entries.map((e) => MapEntry(e.key, true)),
    );

    state = state.copyWith(expansionStates: allExpanded);
  }
}

// Create a provider for the comment expansion state
final postExpansionProvider = showcasePostExpansionOverride;

// Extension method for easier access to a specific post's expansion state
extension PostExpansionStateExtension on PostExpansionState {
  bool isPostExpanded(String postId) {
    return expansionStates[postId] ?? false;
  }
}
