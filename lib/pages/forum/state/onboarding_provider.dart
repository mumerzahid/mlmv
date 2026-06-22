import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/forum/model/response.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:peer_support_mlmv/model/tag.dart';
import 'package:peer_support_mlmv/model/user.dart';
import 'package:peer_support_mlmv/pages/forum/model/post.dart';
import 'package:peer_support_mlmv/pages/forum/model/content.dart';

// Provider for tracking first visit status
final firstVisitProvider = AsyncNotifierProvider<FirstVisitNotifier, bool>(() {
  debugPrint('Creating FirstVisitNotifier');
  return FirstVisitNotifier();
});

class FirstVisitNotifier extends AsyncNotifier<bool> {
  static const String _prefKey = 'is_first_visit';

  @override
  Future<bool> build() async {
    debugPrint('FirstVisitNotifier build - loading from SharedPreferences');
    final prefs = await SharedPreferences.getInstance();
    final isFirstVisit = prefs.getBool(_prefKey) ?? true;
    debugPrint('Loaded isFirstVisit from preferences: $isFirstVisit');
    return isFirstVisit;
  }

  Future<void> markVisited() async {
    debugPrint('Marking app as visited (first visit completed)');
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, false);
      debugPrint('Successfully saved visited status to preferences');
      return false;
    });
  }

  // For testing purposes
  Future<void> resetFirstVisit() async {
    debugPrint('Resetting first visit status for testing');
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, true);
      debugPrint('Successfully reset first visit status in preferences');
      return true;
    });
  }
}

// Provider for the onboarding post
final onboardingPostProvider = Provider<Post>((ref) {
  debugPrint('Creating onboarding post for demo purposes');

  final nestedResponse = Response(
    id: 'onboarding-nested-response',
    content:
        'And this is a reply to a response! Notice how responses can be nested to create threaded conversations. This makes it easy to follow different discussion branches.',
    authorId: const UserId('_'),
    createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
    parentPostId: 'onboarding-post',
    parentResponseId: 'onboarding-response',
    scoreOthers: 1,
    userVote: Vote.None,
    hasChildren: false,
  );

  final exampleResponse = Response(
    id: 'onboarding-response',
    content:
        'This is an example of a response to a post. You can upvote responses you find helpful or reply to continue the conversation.',
    authorId: const UserId('_'),
    createdAt: DateTime.now(),
    parentPostId: 'onboarding-post',
    scoreOthers: 2,
    userVote: Vote.None,
    hasChildren: true,
    replies: [nestedResponse],
  );

  return Post(
    id: 'onboarding-post',
    title: 'Welcome to the Forum!',
    content: 'This is a safe space to share your experiences, ask questions, '
        'and connect with others. Feel free to browse existing posts or create your own. '
        'Remember to be respectful and supportive of each other.',
    tags: [
      Tag.Accessibility,
    ],
    authorId: const UserId('_'),
    createdAt: DateTime.now(),
    comments: [exampleResponse],
    responseCount: 2,
    scoreOthers: 5,
    userVote: Vote.None,
  );
});
