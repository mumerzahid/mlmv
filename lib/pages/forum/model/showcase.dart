import 'package:flutter/material.dart';

sealed class ShowcaseState {
  /// Cast to ShowcaseInProgress if possible
  bool get isInProgress => this is ShowcaseInProgress;
  ShowcaseInProgress? get asInProgress =>
      this is ShowcaseInProgress ? this as ShowcaseInProgress : null;
}

class NoShowcase extends ShowcaseState {}

class ShowcaseInProgress extends ShowcaseState {
  final int currentStep;

  ShowcaseStep get currentShowcaseStep =>
      ShowcaseStep.fromIndex(currentStep) ??
      (throw Exception('Invalid step index'));

  ShowcaseInProgress(this.currentStep)
      : assert(currentStep >= 0 && currentStep < ShowcaseStep.count);
}

// Global keys for showcase items
final newPostButtonKey = GlobalKey();
final refreshButtonKey = GlobalKey();
final postKey = GlobalKey();
final postTagKey = GlobalKey();
final votingKey = GlobalKey();
final upvoteKey = GlobalKey();
final downvoteKey = GlobalKey();
final scoreKey = GlobalKey();
final replyButtonKey = GlobalKey();
final deleteButtonKey = GlobalKey();
final postExpansionKey = GlobalKey();
final commentKey = GlobalKey();
final responseExpansionKey = GlobalKey();
final replyKey = GlobalKey();

enum ShowcaseStep {
  newPostButton,
  refreshButton,
  post,
  postTag,
  voting,
  upvote,
  downvote,
  score,
  replyButton,
  deleteButton,
  postExpansion,
  comment,
  responseExpansion,
  reply;

  const ShowcaseStep();

  static ShowcaseStep? fromIndex(int index) {
    return index < ShowcaseStep.values.length
        ? ShowcaseStep.values[index]
        : null;
  }

  static int get count => ShowcaseStep.values.length;

  static List<GlobalKey> get allShowcaseKeys =>
      ShowcaseStep.values.map((e) => e.globalKey).toList();

  GlobalKey get globalKey => switch (this) {
        newPostButton => newPostButtonKey,
        refreshButton => refreshButtonKey,
        post => postKey,
        postTag => postTagKey,
        voting => votingKey,
        upvote => upvoteKey,
        downvote => downvoteKey,
        score => scoreKey,
        replyButton => replyButtonKey,
        deleteButton => deleteButtonKey,
        postExpansion => postExpansionKey,
        comment => commentKey,
        responseExpansion => responseExpansionKey,
        reply => replyKey
      };
}
