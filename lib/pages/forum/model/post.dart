import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/model/Tag.dart';
import 'package:peer_support_mlmv/model/User.dart';
import 'package:peer_support_mlmv/model/location.dart';
import 'package:peer_support_mlmv/pages/forum/model/content.dart';
import 'package:peer_support_mlmv/pages/forum/model/response.dart';
import 'package:peer_support_mlmv/util/functional.dart';

class Post extends Content {
  final String title;
  final String content;
  final List<Tag> tags;
  final Location? location;
  final List<Response> comments;
  final int responseCount;

  Post({
    required super.id,
    required this.title,
    required this.content,
    required this.tags,
    this.location,
    required super.authorId,
    required super.createdAt,
    required this.comments,
    required this.responseCount,
    required super.scoreOthers,
    required super.userVote,
    super.editedAt,
    super.editedByUserId,
  });

  Post copyWith({
    String? id,
    String? title,
    String? content,
    List<Tag>? tags,
    Location? location,
    UserId? authorId,
    DateTime? createdAt,
    List<Response>? comments,
    int? responseCount,
    int? scoreOthers,
    Vote? userVote,
    DateTime? editedAt,
    UserId? editedByUserId,
  }) {
    return Post(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      location: location ?? this.location,
      authorId: authorId ?? this.authorId,
      createdAt: createdAt ?? this.createdAt,
      comments: comments ?? this.comments,
      responseCount: responseCount ?? this.responseCount,
      scoreOthers: scoreOthers ?? this.scoreOthers,
      userVote: userVote ?? this.userVote,
      editedAt: editedAt ?? this.editedAt,
      editedByUserId: editedByUserId ?? this.editedByUserId,
    );
  }

  factory Post.fromJson(Map<String, dynamic> json) {
    ///Will error if these keys do not exist
    final {
      'id': int id,
      'title': String title,
      'content': String content,
      'user_id': String userId,
      'created_at': String createdAt,
    } = json;

    final String? location = json['location'] as String?;
    final List<dynamic>? responses = json['responses'] as List<dynamic>?;
    final List<dynamic>? responseCount =
        json['response_count'] as List<dynamic>?;
    final int? score = json['count_post_votes'] as int?;

    final userVotesJson = json['post_votes'] as List<dynamic>?;
    final userVoteRowJson = userVotesJson?.firstOrNull as Map<String, dynamic>?;

    final userVoteTypeJson = userVoteRowJson?['vote_type'] as String?;

    final userVote = userVoteTypeJson?.call(Vote.fromDbEnum) ?? Vote.None;

    final List<dynamic>? tagsRaw = json['post_tags'] as List<dynamic>?;

    final tags = tagsRaw
            ?.map((tagData) => tagData['tag'] as String)
            .map(tryParseTagFromName)
            .whereType<Tag>()
            .toList() ??
        [];

    // Parse edit fields
    final String? editedAtString = json['edited_at'] as String?;
    final DateTime? editedAt =
        editedAtString != null ? DateTime.parse(editedAtString) : null;
    final String? editedByUserIdString = json['edited_by_user_id'] as String?;
    final UserId? editedByUserId =
        editedByUserIdString != null ? UserId(editedByUserIdString) : null;

    return Post(
      id: id.toString(),
      title: title,
      content: content,
      tags: tags,
      location: location != null
          ? tryParseLocation(location)
              .mapLeft(
                (error) => debugPrint('Invalid location: $error'),
              )
              .toNullable()
          : null,
      authorId: UserId(userId),
      createdAt: DateTime.parse(createdAt),
      comments: responses == null ? [] : _parseResponses(responses),
      responseCount: responseCount != null && responseCount.isNotEmpty
          ? ((responseCount).first as Map<String, dynamic>)['count'] as int
          : 0,
      scoreOthers: (score ?? 0) - userVote.score,
      userVote: userVote,
      editedAt: editedAt,
      editedByUserId: editedByUserId,
    );
  }

  static List<Response> _parseResponses(List<dynamic> responsesData) =>
      responsesData
          .where((responseData) => responseData['parent_response_id'] == null)
          .map(
            (responseData) =>
                Response.fromJson(responseData as Map<String, dynamic>),
          )
          .toList();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'tags': tags.map((tag) => tag.tagID).toList(),
      'location': location?.locode,
      'user_id': authorId.value,
      'created_at': createdAt.toIso8601String(),
      'responses': comments.map((response) => response.toJson()).toList(),
      'score': score,
      'user_vote': userVote,
      'edited_at': editedAt?.toIso8601String(),
    };
  }

  @override
  ContentType get type => ContentType.post;

  @override
  bool operator ==(Object other) =>
      other is Post &&
      runtimeType == other.runtimeType &&
      id == other.id &&
      title == other.title &&
      content == other.content &&
      tags == other.tags &&
      location == other.location &&
      authorId == other.authorId &&
      createdAt == other.createdAt &&
      comments == other.comments &&
      responseCount == other.responseCount &&
      scoreOthers == other.scoreOthers &&
      userVote == other.userVote &&
      editedAt == other.editedAt;

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      content.hashCode ^
      tags.hashCode ^
      location.hashCode ^
      authorId.hashCode ^
      createdAt.hashCode ^
      comments.hashCode ^
      responseCount.hashCode ^
      scoreOthers.hashCode ^
      userVote.hashCode ^
      editedAt.hashCode;
}
