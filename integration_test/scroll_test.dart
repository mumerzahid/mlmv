import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:peer_support_mlmv/main.dart';
import 'package:peer_support_mlmv/pages/discover/discover_page.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('finds a deep item in a long list', (tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const WrapperApp(child: PeerSupportMaterialApp()));

    await tester.pump();

    final listFinder = find.byType(CustomScrollView);
    final itemFinder = find.byType(VersionInfoText);

    await binding.traceAction(
      () async {
        // Scroll until the item to be found appears.
        await tester.scrollUntilVisible(
          itemFinder,
          500.0,
          scrollable: listFinder,
        );
      },
      reportKey: 'scrolling_timeline',
    );

    // Verify that the item contains the correct text.
    expect(itemFinder, findsOneWidget);
  });
}
