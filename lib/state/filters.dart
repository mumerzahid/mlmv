import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/Tag.dart';
import 'package:peer_support_mlmv/model/User.dart';
import 'package:peer_support_mlmv/model/location.dart';

int bool_to_int(bool input) => input ? 1 : 0;

bool anyCategoryMatchesQuery(
  List<Tag> userTags,
  String queryLowerCase,
) {
  return TagCategory.values.any(
    (tagcategory) => tagcategory.tags.any(
      (categoryTag) =>
          userTags.contains(categoryTag) &&
          allLocalisations.any(
            (l10n) => tagcategory
                .getLabel(l10n)
                .toLowerCase()
                .contains(queryLowerCase),
          ),
    ),
  );
}

bool anyTagMatchesQuery(List<Tag> tags, String queryLowerCase) {
  return tags.any(
    (tag) => allLocalisations.any(
      (l10n) => tag.getLabel(l10n).toLowerCase().contains(queryLowerCase),
    ),
  );
}

bool locationMatchesQuery(Location? location, String queryLowerCase) {
  return location != null &&
      allLocalisations.any(
        (l10n) =>
            location.getLabel(l10n).toLowerCase().contains(queryLowerCase),
      );
}

@immutable
class DiscoverFilter {
  const DiscoverFilter({
    required this.selected_tags,
    required this.searchQuery,
    required this.verified_only,
    required this.location,
  });

  const DiscoverFilter.default_values()
      : selected_tags = const [],
        searchQuery = "",
        verified_only = true,
        location = null;

  final List<Tag> selected_tags;
  final String searchQuery;
  final bool verified_only;
  final Location? location;

  bool hasSelectedTagsInCategory(TagCategory category) {
    List<Tag> tagsInCategory = category.tags;

    return selected_tags.any((tag) => tagsInCategory.contains(tag));
  }

  bool get isDefault =>
      selected_tags.isEmpty &&
      searchQuery.isEmpty &&
      verified_only &&
      location == null;

  bool _matchExtraFilters(User user) {
    // Verify the user if the verified_only flag is true
    if (verified_only && !user.is_verified) {
      return false;
    }

    final searchQueryLowerCase = searchQuery.toLowerCase();

    bool matchedSearch = searchQueryLowerCase.isEmpty ||
        user.name.toLowerCase().contains(searchQueryLowerCase) ||
        anyTagMatchesQuery(user.tags, searchQueryLowerCase) ||
        anyCategoryMatchesQuery(
          user.tags,
          searchQueryLowerCase,
        ) ||
        locationMatchesQuery(user.location, searchQueryLowerCase) ||
        user.bio.toLowerCase().contains(searchQueryLowerCase);

    // If the search did not match any user attributes, return false.
    if (!matchedSearch) {
      return false;
    }

    // If a specific location is set, check that the user's location matches it.
    if (location != null) {
      final userLocation = user.location;
      // Return false if the user's location does not match the filter's location.
      if (userLocation == null ||
          !(location == userLocation ||
              (userLocation is City && location == userLocation.region))) {
        return false;
      }
    }

    // If all conditions are met, return true.
    return true;
  }

  //returns an int representing how well the user matches the filter
  //0 means no match
  int matchPointsForUser(User user) {
    if (!user.is_verified) {
      return 0;
    }

    if (!_matchExtraFilters(user)) {
      return 0;
    }

    //if no tags are selected, then all users match
    if (selected_tags.isEmpty) {
      return 1;
    }

    final matchedTags = selected_tags.fold(
      0,
      (sum, tag) =>
          sum +
          bool_to_int(user.tags.any((userTag) => userTag.tagID == tag.tagID)),
    );

    return matchedTags;
  }

  bool matchTag(Tag tag) {
    return selected_tags.any((selectedTag) => selectedTag.tagID == tag.tagID);
  }

  @override
  String toString() {
    // TODO: implement toString
    return "DiscoverFilter(selected_tags: $selected_tags, searchQuery: $searchQuery, qualified_only: $verified_only, location: $location)";
  }
}

class DiscoverFilterNotifier extends StateNotifier<DiscoverFilter> {
  DiscoverFilterNotifier() : super(const DiscoverFilter.default_values()) {
    _controller = TextEditingController(text: state.searchQuery);
  }

  late final TextEditingController _controller;
  TextEditingController get controller => _controller;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void setLocation(Location? location) {
    state = DiscoverFilter(
      location: location,
      verified_only: state.verified_only,
      selected_tags: state.selected_tags,
      searchQuery: state.searchQuery,
    );
  }

  void setVerifiedOnly(bool qualifiedOnly) {
    state = DiscoverFilter(
      verified_only: qualifiedOnly,
      location: state.location,
      selected_tags: state.selected_tags,
      searchQuery: state.searchQuery,
    );
  }

  void toggleTag(Tag tag) {
    List<Tag> newSelectedTags;

    if (state.selected_tags.contains(tag)) {
      newSelectedTags = state.selected_tags.where((t) => t != tag).toList();
    } else {
      newSelectedTags = [...state.selected_tags, tag];
    }

    state = DiscoverFilter(
      selected_tags: newSelectedTags,
      searchQuery: state.searchQuery,
      verified_only: state.verified_only,
      location: state.location,
    );
  }

  void resetFilters() {
    state = const DiscoverFilter.default_values();
    _controller.text = state.searchQuery;
  }

  void updateSearchQuery(String query) {
    if (query != state.searchQuery) {
      state = DiscoverFilter(
        searchQuery: query,
        selected_tags: state.selected_tags,
        verified_only: state.verified_only,
        location: state.location,
      );
    }
  }
}

final discoverFilterProvider =
    StateNotifierProvider<DiscoverFilterNotifier, DiscoverFilter>(
  (ref) => DiscoverFilterNotifier(),
);
