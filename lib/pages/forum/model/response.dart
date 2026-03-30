import 'package:peer_support_mlmv/model/user.dart';
import 'package:peer_support_mlmv/pages/forum/model/content.dart';
import 'package:peer_support_mlmv/util/functional.dart';

class Response extends Content {
  final String content;
  final List<Response> replies;
  final String parentPostId;
  final String? parentResponseId;
  @override
  final UserId authorId;
  bool hasChildren;

  Response({
    required super.id,
    required this.content,
    required this.authorId,
    required super.createdAt,
    required this.parentPostId,
    this.replies = const [],
    this.parentResponseId,
    super.scoreOthers,
    required super.userVote,
    this.hasChildren = false,
    super.editedAt,
    super.editedByUserId,
  }) : super(
          authorId: authorId,
        );

  Response copyWith({
    String? id,
    String? content,
    UserId? authorId,
    DateTime? createdAt,
    List<Response>? replies,
    String? parentPostId,
    String? parentResponseId,
    int? scoreOthers,
    Vote? userVote,
    bool? showNestedResponses,
    bool? hasChildren,
    DateTime? editedAt,
    UserId? editedByUserId,
  }) {
    return Response(
      id: id ?? this.id,
      content: content ?? this.content,
      authorId: authorId ?? this.authorId,
      createdAt: createdAt ?? this.createdAt,
      replies: replies ?? this.replies,
      parentPostId: parentPostId ?? this.parentPostId,
      parentResponseId: parentResponseId ?? this.parentResponseId,
      scoreOthers: scoreOthers ?? this.scoreOthers,
      userVote: userVote ?? this.userVote,
      hasChildren: hasChildren ?? this.hasChildren,
      editedAt: editedAt ?? this.editedAt,
      editedByUserId: editedByUserId ?? this.editedByUserId,
    );
  }

  factory Response.fromJson(Map<String, dynamic> json) {
    final parentPostId = json['parent_post_id']?.toString();
    if (parentPostId == null) {
      throw const FormatException(
        'Response is missing required parent_post_id',
      );
    }

    // Get vote count from count_response_votes
    final int? score = json['count_response_votes'] as int?;

    // Process user vote data
    final userVotesJson = json['response_votes'] as List<dynamic>?;
    final userVoteRowJson = userVotesJson?.firstOrNull as Map<String, dynamic>?;
    final userVoteTypeJson = userVoteRowJson?['vote_type'] as String?;
    final userVote = userVoteTypeJson?.call(Vote.fromDbEnum) ?? Vote.None;

    // Parse edit fields
    final String? editedAtString = json['edited_at'] as String?;
    final DateTime? editedAt =
        editedAtString != null ? DateTime.parse(editedAtString) : null;
    final String? editedByUserIdString = json['edited_by_user_id'] as String?;
    final UserId? editedByUserId =
        editedByUserIdString != null ? UserId(editedByUserIdString) : null;

    return Response(
      id: json['id']?.toString() ?? '',
      content: json['content'] as String? ?? '',
      authorId: UserId(json['user_id']?.toString() ?? ''),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      parentPostId: parentPostId,
      parentResponseId: json['parent_response_id']?.toString(),
      scoreOthers: (score ?? 0) - userVote.score, // Adjust for user's vote
      replies: (json['responses'] as List<dynamic>?)
              ?.map(
                (replyJson) =>
                    Response.fromJson(replyJson as Map<String, dynamic>),
              )
              .toList() ??
          [],
      hasChildren: (json['child_count'] as List?)?.isNotEmpty ?? false,
      userVote: userVote,
      editedAt: editedAt,
      editedByUserId: editedByUserId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'user_id': authorId.value,
      'created_at': createdAt.toIso8601String(),
      'parent_post_id': parentPostId,
      'parent_response_id': parentResponseId,
      'edited_at': editedAt?.toIso8601String(),
    };
  }

  @override
  ContentType get type => ContentType.response;
}
