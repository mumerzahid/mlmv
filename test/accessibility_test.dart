import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/__generated__/l10n.dart';
import 'package:peer_support_mlmv/pages/discover/discover_page.dart';
import 'package:peer_support_mlmv/pages/discover/discover_filters.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/forum_page.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/post_page.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/new_post_dialog.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/post_widget.dart'
    show PostId;
import 'package:peer_support_mlmv/pages/forum/state/forum_state.dart';
import 'package:peer_support_mlmv/pages/forum/state/showcase.dart';
import 'package:peer_support_mlmv/pages/forum/model/showcase.dart';
import 'package:peer_support_mlmv/pages/forum/model/post.dart';
import 'package:peer_support_mlmv/pages/forum/model/content.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peer_support_mlmv/pages/forum/state/onboarding_provider.dart';
import 'package:peer_support_mlmv/pages/chat/chats_page.dart';
import 'package:peer_support_mlmv/pages/chat/chat_page.dart';
import 'package:peer_support_mlmv/pages/profile/view_profile.dart';
import 'package:peer_support_mlmv/pages/profile/edit_profile.dart';
import 'package:peer_support_mlmv/pages/auth/QuickAuthWidget.dart';
import 'package:peer_support_mlmv/pages/admin/admin_console.dart';
import 'package:peer_support_mlmv/pages/admin/user_management.dart';
import 'package:peer_support_mlmv/state/misc.dart';
import 'package:peer_support_mlmv/state/user.dart';
import 'package:peer_support_mlmv/state/chat.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:peer_support_mlmv/state/edit_user.dart';
import 'package:peer_support_mlmv/state/profile_picture.dart';
import 'package:peer_support_mlmv/state/kpi.dart';
import 'package:peer_support_mlmv/state/filters.dart';
import 'package:peer_support_mlmv/model/chat.dart';
import 'package:peer_support_mlmv/model/auth.dart' as auth_model;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:peer_support_mlmv/model/User.dart' as model;
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart' as stream;

class MockForumNotifier extends ForumNotifier {
  final ForumState initialState;
  MockForumNotifier(this.initialState);

  @override
  ForumState build() => initialState;
}

class MockShowcaseStateController extends ShowcaseStateController {
  @override
  ShowcaseState build() => NoShowcase();
}

class MockFirstVisitNotifier extends FirstVisitNotifier {
  @override
  Future<bool> build() async => false;
}

class MockUserAuthNotifier extends UserAuthNotifier {
  @override
  Future<auth_model.UserAuth?> build() async => null;
}

class MockUserDraftNotifier extends UserDraftNotifier {
  final model.User? initialUser;
  MockUserDraftNotifier(this.initialUser);

  @override
  model.User? build() => initialUser;
}

class MockDiscoverFilterNotifier extends DiscoverFilterNotifier {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // GoogleFonts runtime fetching is disabled to avoid network errors in tests.
  // We also override the textTheme in createTestWidget to avoid font-loading errors.
  GoogleFonts.config.allowRuntimeFetching = false;

  final dummyUser = model.User(
    uuid: const model.UserId('user-1'),
    name: 'Test User',
    tags: [],
    bio: 'Test Bio',
    is_supporter: false,
    is_verified: true,
    location: null,
  );

  final dummySupporter = model.User(
    uuid: const model.UserId('supporter-1'),
    name: 'Test Supporter',
    tags: [],
    bio: 'Test Bio',
    is_supporter: true,
    is_verified: true,
    location: null,
  );

  final streamClient = stream.StreamChatClient('dummy-key');
  final dummyChannel = streamClient.channel('messaging', id: 'chat-1');

  final dummyChat = ChatProvidingSupport(
    ChatId(1),
    dummyUser,
    dummySupporter,
    dummyChannel,
  );

  final dummyPost = Post(
    id: 'post-1',
    title: 'Test Post',
    content: 'Test Content',
    tags: [],
    authorId: const model.UserId('user-1'),
    createdAt: DateTime.now(),
    comments: [],
    responseCount: 0,
    scoreOthers: 0,
    userVote: Vote.None,
  );

  Widget createTestWidget(Widget child,
      {List<Override> extraOverrides = const []}) {
    return ProviderScope(
      overrides: [
        packageInfoProvider.overrideWith((ref) => PackageInfo(
              appName: 'Peer Support',
              packageName: 'org.mylifemyvoice.peersupport',
              version: '1.0.0',
              buildNumber: '1',
            )),
        filteredSupportersProvider.overrideWith((ref) => <model.User>[]),
        supportersProvider.overrideWith((ref) => <model.User>[]),
        showcaseInProgressProvider.overrideWith((ref) => false),
        showcaseStateProvider.overrideWith(() => MockShowcaseStateController()),
        firstVisitProvider.overrideWith(() => MockFirstVisitNotifier()),
        forumProvider.overrideWith(
            () => MockForumNotifier(ForumState(posts: [dummyPost]))),
        filteredStalePostsProvider.overrideWith((ref) => []),
        chatIdsProvider.overrideWith((ref) => Stream.value([ChatId(1)])),
        chatFromIdProvider(ChatId(1))
            .overrideWith((ref) => Stream.value(dummyChat)),
        publicUserProvider(const model.UserId('user-1'))
            .overrideWith((ref) => Stream.value(dummyUser)),
        blockedUsersProvider
            .overrideWith((ref) => Stream.value(<model.UserId>{})),
        UserAuthNotifierProvider.overrideWith(() => MockUserAuthNotifier()),
        currentUserIdProvider
            .overrideWith((ref) => const model.UserId('user-1')),
        currentUserInfoNetworkProvider.overrideWith((ref) => dummyUser),
        userDraftProvider.overrideWith(() => MockUserDraftNotifier(dummyUser)),
        draftHasChanges.overrideWith((ref) => false),
        currentUserProvider.overrideWith((ref) => dummyUser),
        draftProfilePictureProvider.overrideWith((ref) => null),
        discoverFilterProvider
            .overrideWith((ref) => MockDiscoverFilterNotifier()),
        newChatsPerMonthProvider.overrideWith((ref) => {'Jan': 5, 'Feb': 10}),
        newChatUsersPerMonthProvider
            .overrideWith((ref) => {'Jan': 5, 'Feb': 10}),
        modifiedChatsPerMonthProvider
            .overrideWith((ref) => {'Jan': 5, 'Feb': 10}),
        continuingUsersPerMonthProvider
            .overrideWith((ref) => {'Jan': 5, 'Feb': 10}),
        adminUsersProvider.overrideWith((ref) => []),
        ...extraOverrides,
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en')],
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF091B38), // darkBlueFg
            primary: const Color(0xFF091B38),
            onPrimary: Colors.white,
            surface: const Color(0xFFEDF2F7), // lightBlueBg
            secondary: const Color(0xFFA6DCA2), // lightGreen
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF091B38),
              foregroundColor: Colors.white,
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF091B38),
              foregroundColor: Colors.white,
            ),
          ),
        ),
        home: Scaffold(body: child),
      ),
    );
  }

  group('Accessibility Audits', () {
    testWidgets('DiscoverPage', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(createTestWidget(const DiscoverPage()));
      await tester.pump(const Duration(seconds: 1)); // Handle animations

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });

    testWidgets('ForumPage', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(createTestWidget(const ForumPage()));
      await tester.pump(const Duration(seconds: 1)); // Handle animations

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });

    testWidgets('PostPage', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(
          createTestWidget(PostPage(postId: const PostId('post-1'))));
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });

    testWidgets('Chats Page', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(createTestWidget(const Chats()));
      await tester.pump(const Duration(seconds: 1)); // Handle animations

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });

    testWidgets('ChatPage', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(createTestWidget(ChatPage(chat_id: ChatId(1))));
      await tester.pump(const Duration(seconds: 1)); // Handle animations

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });

    testWidgets('ViewProfilePage', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(
          createTestWidget(const ViewProfilePage(model.UserId('user-1'))));
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });

    testWidgets('EditProfile', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(createTestWidget(const EditProfile()));
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });

    testWidgets('QuickAuthWidget', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(createTestWidget(const QuickAuthWidget()));
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });

    testWidgets('AdminConsolePage', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(createTestWidget(const AdminConsolePage()));
      await tester.pump(const Duration(seconds: 1)); // Handle animations

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });

    testWidgets('UserManagementCard', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(createTestWidget(const UserManagementCard()));
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });

    testWidgets('DiscoverFiltersWidget', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(createTestWidget(const DiscoverFiltersWidget()));
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });

    testWidgets('NewPostDialog', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(createTestWidget(const NewPostDialog()));
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });
  });
}
