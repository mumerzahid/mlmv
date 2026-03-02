import 'package:collection/collection.dart';
import 'package:peer_support_mlmv/model/User.dart';

enum ContentType {
  post,
  response,
}

enum Vote {
  Upvote,
  Downvote,
  None;

  bool get isUpvote => this == Vote.Upvote;
  bool get isDownvote => this == Vote.Downvote;
  bool get isNoVote => this == Vote.None;

  int get score => switch (this) {
        Vote.Upvote => 1,
        Vote.Downvote => -1,
        Vote.None => 0,
      };

  String? get dbEnum => switch (this) {
        Vote.Upvote => 'upvote',
        Vote.Downvote => 'downvote',
        Vote.None => null,
      };

  static Vote? fromDbEnum(String dbEnum) {
    return Vote.values.firstWhereOrNull((element) => element.dbEnum == dbEnum);
  }
}

abstract class Content {
  final String id;
  final UserId authorId;
  final DateTime createdAt;

  ///Total of scores not including the current user
  final int scoreOthers;

  ///null if the user hasn't voted up or down.
  final Vote userVote;

  /// Time of the last edit (null if never edited)
  final DateTime? editedAt;

  /// User ID of who last edited this content (null if never edited)
  final UserId? editedByUserId;

  Content({
    required this.id,
    required this.authorId,
    required this.createdAt,
    this.scoreOthers = 0,
    required this.userVote,
    this.editedAt,
    this.editedByUserId,
  });

  int get score => scoreOthers + userVote.score;

  /// Returns true if content has been edited
  bool get isEdited => editedAt != null;

  /// Returns true if the edited indicator should be shown
  /// (edited after 3 minute grace period)
  bool get showEditedIndicator {
    if (editedAt == null) return false;
    final timeSinceCreation = editedAt!.difference(createdAt);
    return timeSinceCreation.inMinutes >= 3;
  }

  ContentType get type;
}
