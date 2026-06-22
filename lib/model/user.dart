import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:peer_support_mlmv/model/location.dart';
import 'package:peer_support_mlmv/model/tag.dart';
import 'package:peer_support_mlmv/util/mock_data.dart';
part 'user.freezed.dart';

class UserId implements Comparable<UserId> {
  final String _id;
  const UserId(String id) : _id = id;
  String get value => _id;

  @override
  String toString() => value;

  @override
  int get hashCode => value.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserId &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int compareTo(UserId other) => value.compareTo(other.value);

  Color generateColor(Brightness brightness) =>
      randomColor(hashCode, brightness: brightness);
}

@freezed
class User with _$User {
  const User._();

  const factory User({
    required UserId uuid,
    required String name,
    required String bio,
    required bool is_supporter,
    required List<Tag> tags,
    required bool is_verified,
    required Location? location,
    @Default(false) bool is_mod,
    @Default(false) bool is_admin,
  }) = _User;

  bool hasSelectedTagsInCategory(TagCategory category) {
    return category.tags.where((element) => tags.contains(element)).isNotEmpty;
  }
}
