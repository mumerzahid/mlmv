import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/model/Tag.dart';
import 'package:peer_support_mlmv/pages/forum/model/content.dart';
import 'package:peer_support_mlmv/pages/forum/model/response.dart';
import 'package:peer_support_mlmv/pages/forum/model/post.dart';
import 'package:peer_support_mlmv/pages/forum/state/showcase.dart';
import 'package:peer_support_mlmv/pages/forum/util/forum_repository.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/responsive_thread_extension.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:peer_support_mlmv/state/supabase_client.dart';
import 'package:peer_support_mlmv/model/location.dart';
import 'package:peer_support_mlmv/state/filters.dart';

class ForumState {
  final List<Post> posts;
  final bool isLoading;
  final String? error;
  final DateTime lastRefresh;

  ForumState({
    required this.posts,
    this.isLoading = false,
    this.error,
    DateTime? lastRefresh,
  }) : lastRefresh = lastRefresh ?? DateTime.now();

  ForumState copyWith({
    List<Post>? posts,
    bool? isLoading,
    String? error,
    DateTime? lastRefresh,
  }) {
    return ForumState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      lastRefresh: lastRefresh ?? this.lastRefresh,
    );
  }
}

class ForumNotifier extends Notifier<ForumState> {
  @override
  ForumState build() {
    ref.listen(currentUserIdProvider, (previous, next) {
      final previousUserId = previous?.valueOrNull?.value;
      final nextUserId = next.valueOrNull?.value;

      if (previousUserId != nextUserId) {
        // state = state.copyWith(isLoading: true);
        refreshPosts();
      }
    });
    _fetchPosts();
    return ForumState(posts: [], isLoading: true);
  }

  Future<ForumRepository> get repository async {
    final supabase = await ref.read(supabaseClientProvider.future);
    return ForumRepository(supabase);
  }

  Future<void> _fetchPosts() async {
    final userId = await ref.read(currentUserIdProvider.future);
    final userIdValue = userId?.value;

    try {
      final repo = await repository;
      final response = await repo.fetchPosts(userIdValue);

      final posts = response.map((postData) {
        try {
          final post = Post.fromJson(postData);
          return post.copyWith(comments: _sortResponses(post.comments));
        } catch (e, stackTrace) {
          rethrow;
        }
      }).toList();

      state = state.copyWith(posts: posts, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      debugPrint('Error fetching posts: $e');
    }
  }

  // void
  Future<void> voteOnPost(String postId, Vote vote) async {
    final userId = ref.read(currentUserIdProvider).value;
    if (userId == null) {
      debugPrint('User not logged in');
      return;
    }

    final post = state.posts.firstWhere((p) => p.id == postId);
    final actionedVote = vote == post.userVote ? Vote.None : vote;

    /// Optimistic update
    final newPost = post.copyWith(
      userVote: actionedVote,
    );

    state = state.copyWith(
      posts: state.posts.map((p) => p.id == postId ? newPost : p).toList(),
    );

    try {
      final repo = await repository;
      await repo.voteOnPost(postId, userId.value, actionedVote.dbEnum);
    } catch (e) {
      debugPrint('Error voting on post: $e');
      // Revert optimistic update on error
      state = state.copyWith(
        posts: state.posts.map((p) => p.id == postId ? post : p).toList(),
      );
    }
  }

  Future<void> voteOnResponse(
    String responseId,
    String postId,
    Vote vote,
  ) async {
    final userId = ref.read(currentUserIdProvider).value;
    if (userId == null) {
      debugPrint('User not logged in');
      return;
    }

    // Find the response
    Response? response = _findResponseById(responseId, postId);
    if (response == null) {
      debugPrint('Response not found');
      return;
    }

    final actionedVote = vote == response.userVote ? Vote.None : vote;

    // Create updated response with new vote
    final updatedResponse = response.copyWith(
      userVote: actionedVote,
    );

    // Optimistic update
    state = state.copyWith(
      posts: state.posts.map((post) {
        if (post.id == postId) {
          return post.copyWith(
            comments: _updateNestedResponses(post.comments, updatedResponse),
          );
        }
        return post;
      }).toList(),
    );

    try {
      final repo = await repository;
      await repo.voteOnResponse(responseId, userId.value, actionedVote.dbEnum);
    } catch (e) {
      debugPrint('Error voting on comment: $e');
      // Revert optimistic update on error
      state = state.copyWith(
        posts: state.posts.map((post) {
          if (post.id == postId) {
            return post.copyWith(
              comments: _updateNestedResponses(post.comments, response),
            );
          }
          return post;
        }).toList(),
      );
    }
  }

  Future<List<Response>> fetchNestedResponses(String parentResponseId) async {
    try {
      final repo = await repository;
      final response = await repo.fetchNestedResponses(parentResponseId);

      return response
          .map((responseData) => Response.fromJson(responseData))
          .toList();
    } catch (e) {
      debugPrint('Error fetching nested responses: $e');
      return [];
    }
  }

  Future<void> setResponseExpansion(
    String responseId,
    String postId,
    bool expand,
    WidgetRef ref,
  ) async {
    Response? response = _findResponseById(responseId, postId);
    if (response == null) return;

    // Get current expansion state from provider
    final isCurrentlyExpanded = ref
        .read(desiredResponseExpansionProvider)
        .isResponseExpanded(response.id);

    // Only proceed if state is changing
    if (isCurrentlyExpanded == expand) return;

    // If expanding and we need to load data
    if (expand && response.replies.isEmpty && response.hasChildren) {
      // Fetch nested responses
      final nestedResponsesAsync =
          ref.read(nestedResponseProvider(responseId).future);

      // Update UI state immediately to show loading indicator if needed
      ref
          .read(desiredResponseExpansionProvider.notifier)
          .setExpansion(responseId, true);

      // Wait for data
      final nestedResponses = await nestedResponsesAsync;

      // Update the response with loaded replies
      updateResponse(response.copyWith(replies: nestedResponses));
    } else {
      // Just update the UI state
      if (expand) {
        ref
            .read(desiredResponseExpansionProvider.notifier)
            .setExpansion(responseId, true);
      } else {
        ref
            .read(desiredResponseExpansionProvider.notifier)
            .clearExpansion(responseId);
      }
    }
  }

  Future<void> toggleResponseExpansion(
    String responseId,
    String postId,
    WidgetRef ref,
  ) async {
    // Find the response
    Response? response = _findResponseById(responseId, postId);
    if (response == null) {
      return;
    }

    // Get current expansion state
    final isCurrentlyExpanded = ref
        .read(desiredResponseExpansionProvider)
        .isResponseExpanded(response.id);

    // Toggle to the opposite state
    await setResponseExpansion(
      responseId,
      postId,
      !isCurrentlyExpanded,
      ref,
    );
  }

  // Helper method to find a response
  Response? _findResponseById(String responseId, String postId) {
    final post = state.posts.firstWhereOrNull((post) => post.id == postId);
    return post != null
        ? _findResponseInNestedComments(post.comments, responseId)
        : null;
  }

  // Helper method to find a response in nested comments
  Response? _findResponseInNestedComments(
    List<Response> responses,
    String responseId,
  ) {
    for (final response in responses) {
      if (response.id == responseId) return response;

      if (response.replies.isNotEmpty) {
        final found =
            _findResponseInNestedComments(response.replies, responseId);
        if (found != null) return found;
      }
    }
    return null;
  }

  Future<void> createPost({
    required String content,
    required String title,
    List<Tag>? tags,
    Location? location,
  }) async {
    final userId = await ref.read(currentUserIdProvider.future);

    if (userId == null) {
      debugPrint('User not logged in');
      return;
    }

    try {
      final repo = await repository;
      final response = await repo.createPost(
        userId: userId.value,
        content: content,
        title: title,
        tags: tags,
        location: location,
      );

      // Create a new Post object with the tags
      final newPost = Post.fromJson(response).copyWith(tags: tags);

      state = state.copyWith(
        posts: [newPost, ...state.posts],
      );
    } catch (e) {
      debugPrint('Error creating post: $e');
      rethrow;
    }
  }

  List<Response> _sortResponses(List<Response> responses) {
    final currentUserId = ref.read(currentUserIdProvider).valueOrNull?.value;

    // Sort the immediate responses
    var sortedResponses = responses
        .sortedBy((response) => response.createdAt)
        .sortedBy<num>((response) => response.score)
        .reversed
        .sortedBy<num>((response) => response.userVote == Vote.Upvote ? 0 : 1)
        .sortedBy<num>(
          (response) => response.authorId.value == currentUserId ? 0 : 1,
        )
        .toList();

    // Recursively sort nested responses
    return sortedResponses.map((response) {
      if (response.replies.isNotEmpty) {
        return response.copyWith(
          replies: _sortResponses(response.replies),
        );
      }
      return response;
    }).toList();
  }

  Future<void> createResponse({
    required String content,
    required String postId,
    String? parentResponseId,
  }) async {
    final currentUserId = await ref.read(currentUserIdProvider.future);
    if (currentUserId == null) {
      debugPrint('No user logged in');
      return;
    } else {
      debugPrint('Current user ID: ${currentUserId.value}');
    }

    // Optimistic update
    final optimisticResponse = Response(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      content: content,
      authorId: currentUserId,
      createdAt: DateTime.now(),
      parentPostId: postId,
      parentResponseId: parentResponseId,
      userVote: Vote.None,
    );

    state = state.copyWith(
      posts: state.posts.map((post) {
        if (post.id == postId) {
          final updatedComments = parentResponseId == null
              ? [...post.comments, optimisticResponse]
              : _addNestedResponse(
                  post.comments,
                  parentResponseId,
                  optimisticResponse,
                );
          return post.copyWith(
            comments: _sortResponses(updatedComments),
            responseCount: post.responseCount + 1,
          );
        }
        return post;
      }).toList(),
    );

    try {
      final repo = await repository;
      final newResponse = await repo.createResponse(
        content: content,
        userId: currentUserId.value,
        postId: postId,
        parentResponseId: parentResponseId,
      );

      final updatedResponse = Response.fromJson(newResponse);

      // Update state with the actual response from the server
      state = state.copyWith(
        posts: state.posts.map((post) {
          if (post.id == postId) {
            final updatedComments = _replaceOptimisticResponse(
              post.comments,
              optimisticResponse.id,
              updatedResponse,
            );
            return post.copyWith(
              comments: _sortResponses(updatedComments),
            );
          }
          return post;
        }).toList(),
      );
    } catch (e, stackTrace) {
      // Revert the optimistic update in case of an error
      state = state.copyWith(
        posts: state.posts.map((post) {
          if (post.id == postId) {
            return post.copyWith(
              comments: _removeOptimisticResponse(
                post.comments,
                optimisticResponse.id,
              ),
              responseCount: post.responseCount - 1,
            );
          }
          return post;
        }).toList(),
      );
      debugPrint('Error creating response: $e');
      debugPrint('Stack trace: $stackTrace');
    }
  }

  List<Response> _replaceOptimisticResponse(
    List<Response> responses,
    String optimisticId,
    Response actualResponse,
  ) {
    return responses.map((response) {
      if (response.id == optimisticId) {
        return actualResponse;
      }
      if (response.replies.isNotEmpty) {
        return response.copyWith(
          replies: _replaceOptimisticResponse(
            response.replies,
            optimisticId,
            actualResponse,
          ),
        );
      }
      return response;
    }).toList();
  }

  List<Response> _removeOptimisticResponse(
    List<Response> responses,
    String optimisticId,
  ) {
    return responses
        .where((response) => response.id != optimisticId)
        .map((response) {
      if (response.replies.isNotEmpty) {
        return response.copyWith(
          replies: _removeOptimisticResponse(response.replies, optimisticId),
        );
      }
      return response;
    }).toList();
  }

  List<Response> _addNestedResponse(
    List<Response> responses,
    String parentId,
    Response newResponse,
  ) {
    return responses.map((response) {
      if (response.id == parentId) {
        return response.copyWith(
          replies: [...response.replies, newResponse],
          hasChildren: true,
          showNestedResponses: true,
        );
      }
      if (response.replies.isNotEmpty) {
        return response.copyWith(
          replies: _addNestedResponse(response.replies, parentId, newResponse),
        );
      }
      return response;
    }).toList();
  }

  Future<void> updateResponse(Response updatedResponse) async {
    try {
      final userId = await ref.read(currentUserIdProvider.future);
      if (userId == null) {
        throw Exception('User not logged in');
      }

      final repo = await repository;
      await repo.updateResponse(
        updatedResponse.id,
        updatedResponse.content,
        userId.value,
      );

      state = state.copyWith(
        posts: state.posts.map((post) {
          final updatedResponses =
              _updateNestedResponses(post.comments, updatedResponse);
          return post.copyWith(comments: updatedResponses);
        }).toList(),
      );
    } catch (e) {
      debugPrint('Error updating response: $e');
    }
  }

  List<Response> _updateNestedResponses(
    List<Response> responses,
    Response updatedResponse,
  ) {
    return responses.map((response) {
      if (response.id == updatedResponse.id) {
        return updatedResponse;
      }
      if (response.replies.isNotEmpty) {
        final updatedReplies =
            _updateNestedResponses(response.replies, updatedResponse);
        return response.copyWith(replies: updatedReplies);
      }
      return response;
    }).toList();
  }

  void updatePost(Post post) {
    state = state.copyWith(
      posts: state.posts.map((p) => p.id == post.id ? post : p).toList(),
    );
  }

  Future<void> refreshPosts() async {
    await _fetchPosts();
    state = state.copyWith(lastRefresh: DateTime.now());
  }

  Future<void> refreshSinglePost(String postId) async {
    try {
      final repo = await repository;
      final response = await repo.fetchSinglePost(postId);

      final unsortedPost = Post.fromJson(response);

      final updatedPost = unsortedPost.copyWith(
        comments: _sortResponses(unsortedPost.comments),
      );

      state = state.copyWith(
        posts: state.posts
            .map((post) => post.id == postId ? updatedPost : post)
            .toList(),
      );
    } catch (e) {
      debugPrint('Error refreshing single post: $e');
    }
  }

  Future<void> deletePost(String id) async {
    try {
      debugPrint('Attempting to delete post with ID: $id');

      final postExists = state.posts.any((post) => post.id == id);
      debugPrint('Post exists in state: $postExists');

      if (!postExists) {
        throw Exception('Post not found: $id');
      }

      // Optimistically update the UI
      state = state.copyWith(
        posts: state.posts.where((post) => post.id != id).toList(),
      );

      final repo = await repository;
      await repo.deletePost(id);
      debugPrint('Delete operation completed');
    } catch (e) {
      debugPrint('Error deleting post: $e');
      debugPrint('Error type: ${e.runtimeType}');

      // If it fails, revert the optimistic update by refreshing the posts
      _fetchPosts();

      rethrow;
    }
  }

  Future<void> deleteResponse(String responseId, String postId) async {
    try {
      debugPrint('Attempting to delete response with ID: $responseId');

      // Find the post containing the response
      final post = state.posts.firstWhere(
        (post) => post.id == postId,
        orElse: () => throw Exception('Post not found: $postId'),
      );

      // Check if response exists in any level of the comments
      bool responseExists = _findResponseInComments(post.comments, responseId);
      debugPrint('Response exists in state: $responseExists');

      if (!responseExists) {
        throw Exception('Response not found: $responseId');
      }

      // Optimistically update the UI
      state = state.copyWith(
        posts: state.posts.map((post) {
          if (post.id == postId) {
            return post.copyWith(
              comments: _removeResponseFromComments(post.comments, responseId),
              responseCount: post.responseCount - 1,
            );
          }
          return post;
        }).toList(),
      );

      final repo = await repository;
      await repo.deleteResponse(responseId);
      debugPrint('Delete response operation completed');

      await refreshSinglePost(postId);
    } catch (e) {
      debugPrint('Error deleting response: $e');
      debugPrint('Error type: ${e.runtimeType}');

      // If it fails, revert the optimistic update by refreshing the posts
      _fetchPosts();

      rethrow;
    }
  }

  Future<void> editPost({
    required String postId,
    required String content,
  }) async {
    try {
      // Get current user ID
      final userId = await ref.read(currentUserIdProvider.future);
      if (userId == null) {
        throw Exception('User not logged in');
      }

      // Find the post to edit
      final post = state.posts.firstWhereOrNull((p) => p.id == postId);
      if (post == null) {
        throw Exception('Post not found: $postId');
      }

      // Optimistically update the UI
      final optimisticPost = post.copyWith(
        content: content,
        editedAt: DateTime.now(),
      );

      state = state.copyWith(
        posts: state.posts
            .map((p) => p.id == postId ? optimisticPost : p)
            .toList(),
      );

      // Make the API call
      final repo = await repository;
      final response = await repo.updatePost(
        postId: postId,
        content: content,
        userId: userId.value,
      );

      // Update with the actual response from the server
      final updatedPost = Post.fromJson(response).copyWith(
        comments: post.comments, // Preserve existing comments
        responseCount: post.responseCount,
      );

      state = state.copyWith(
        posts:
            state.posts.map((p) => p.id == postId ? updatedPost : p).toList(),
      );
    } catch (e) {
      debugPrint('Error editing post: $e');
      // Revert the optimistic update by refreshing
      await refreshSinglePost(postId);
      rethrow;
    }
  }

  Future<void> editResponse({
    required String responseId,
    required String postId,
    required String content,
  }) async {
    try {
      // Get current user ID
      final userId = await ref.read(currentUserIdProvider.future);
      if (userId == null) {
        throw Exception('User not logged in');
      }

      // Find the response to edit
      final post = state.posts.firstWhereOrNull((p) => p.id == postId);
      if (post == null) {
        throw Exception('Post not found: $postId');
      }

      final response = _findResponseById(responseId, postId);
      if (response == null) {
        throw Exception('Response not found: $responseId');
      }

      // Optimistically update the UI
      final optimisticResponse = response.copyWith(
        content: content,
        editedAt: DateTime.now(),
      );

      state = state.copyWith(
        posts: state.posts.map((p) {
          if (p.id == postId) {
            return p.copyWith(
              comments: _updateNestedResponses(p.comments, optimisticResponse),
            );
          }
          return p;
        }).toList(),
      );

      // Make the API call
      final repo = await repository;
      final responseData = await repo.updateResponse(
        responseId,
        content,
        userId.value,
        returnData: true,
      );

      // Update with the actual response from the server
      final updatedResponse = Response.fromJson(responseData!).copyWith(
        replies: response.replies, // Preserve existing replies
      );

      state = state.copyWith(
        posts: state.posts.map((p) {
          if (p.id == postId) {
            return p.copyWith(
              comments: _updateNestedResponses(p.comments, updatedResponse),
            );
          }
          return p;
        }).toList(),
      );
    } catch (e) {
      debugPrint('Error editing response: $e');
      // Revert the optimistic update by refreshing
      await refreshSinglePost(postId);
      rethrow;
    }
  }

// Helper function to find a response in the nested comments structure
  bool _findResponseInComments(List<Response> comments, String responseId) {
    for (final comment in comments) {
      if (comment.id == responseId) return true;
      if (comment.replies.isNotEmpty) {
        final found = _findResponseInComments(comment.replies, responseId);
        if (found) return true;
      }
    }
    return false;
  }

// Helper function to remove a response from the nested comments structure
  List<Response> _removeResponseFromComments(
    List<Response> comments,
    String responseId,
  ) {
    return comments.where((comment) => comment.id != responseId).map((comment) {
      if (comment.replies.isNotEmpty) {
        return comment.copyWith(
          replies: _removeResponseFromComments(comment.replies, responseId),
        );
      }
      return comment;
    }).toList();
  }
}

final forumProvider =
    NotifierProvider<ForumNotifier, ForumState>(() => ForumNotifier());

final postProvider = Provider.family<Post, String>((ref, postId) {
  final forumState = ref.watch(forumProvider);
  return forumState.posts.firstWhere(
    (p) => p.id == postId,
    orElse: () => throw Exception('Post not found: $postId'),
  );
});

///This is a wrapper around a List
///A list is a subtype of [Object], so equality is based off the specific object reference.
///This overrides it to compare the contents of the list instead.
class PostIds {
  final List<String> postIds;
  PostIds(this.postIds);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is PostIds && postIds.equals(other.postIds);
  }

  @override
  int get hashCode => postIds.map((e) => e.hashCode).reduce((x, b) => x ^ b);
}

final postIdsProvider = Provider<PostIds>((ref) {
  final forumState = ref.watch(forumProvider);
  final postIds = forumState.posts.map((p) => p.id).toList();
  return PostIds(postIds);
});

///Will only change when the filters change, not when the post contents change
final filteredStalePostsProvider = Provider.autoDispose<List<Post>>((ref) {
  final postIds = ref.watch(postIdsProvider).postIds;
  final filters = ref.watch(discoverFilterProvider);
  final lastRefresh =
      ref.watch(forumProvider.select((state) => state.lastRefresh));
  final currentUserId = ref.read(currentUserIdProvider).valueOrNull?.value;

  final posts =
      postIds.map((postId) => ref.read(postProvider(postId))).toList();

  final filteredPosts = posts
      .where((post) {
        // Apply search filter
        if (filters.searchQuery.isNotEmpty) {
          final query = filters.searchQuery.toLowerCase();
          if (!post.title.toLowerCase().contains(query) &&
              !post.content.toLowerCase().contains(query) &&
              !post.tags
                  .any((tag) => tag.tagID.toLowerCase().contains(query)) &&
              !locationMatchesQuery(post.location, query)) {
            return false;
          }
        }

        // Apply tag filter
        if (filters.selected_tags.isNotEmpty &&
            !post.tags.any((tag) => filters.selected_tags.contains(tag))) {
          return false;
        }

        // Apply location filter
        if (filters.location != null) {
          if (post.location == null) return false;
          if (filters.location is Region) {
            if (post.location is City) {
              return (post.location as City).region == filters.location;
            } else {
              return post.location == filters.location;
            }
          } else {
            return post.location == filters.location;
          }
        }

        return true;
      })
      .sortedBy((element) => element.createdAt)
      .sortedBy<num>((element) => element.score)
      .reversed
      // my upvoted content at the top
      .sortedBy<num>((element) => element.userVote == Vote.Upvote ? 0 : 1)
      // my created content at the very top
      .sortedBy<num>(
        (element) => element.authorId.value == currentUserId ? 0 : 1,
      )
      .toList();
  return filteredPosts;
});

final forumScrollControllerProvider = Provider<ScrollController>((ref) {
  final controller = ScrollController();
  ref.onDispose(() => controller.dispose());
  return controller;
});

class ScrollOffsetNotifier extends Notifier<double> {
  @override
  double build() {
    final isTourActive = ref.watch(showcaseInProgressProvider);

    if (isTourActive) {
      return 0.0;
    }

    final scrollController = ref.watch(forumScrollControllerProvider);

    void onScroll() {
      if (state != scrollController.offset) {
        state = scrollController.offset;
      }
    }

    scrollController.addListener(onScroll);

    ref.onDispose(() => scrollController.removeListener(onScroll));

    return scrollController.hasClients ? scrollController.offset : 0.0;
  }
}

/// A provider that exposes the current scroll offset of the forum's scroll view.
final forumScrollOffsetProvider =
    NotifierProvider<ScrollOffsetNotifier, double>(ScrollOffsetNotifier.new);

final nestedResponseProvider = FutureProvider.family<List<Response>, String>(
    (ref, parentResponseId) async {
  return await ref
      .read(forumProvider.notifier)
      .fetchNestedResponses(parentResponseId);
});
