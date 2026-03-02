import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:peer_support_mlmv/l10n/__generated__/l10n_en.dart';
import 'package:peer_support_mlmv/main.dart';
import 'package:peer_support_mlmv/pages/auth/AuthRequiredWidget.dart';
import 'package:peer_support_mlmv/pages/auth/QuickAuthWidget.dart';
import 'package:peer_support_mlmv/pages/discover/discover_page.dart';

import 'util.dart';

void main() {
  var binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets("Login my chats test", (tester) async {
    await tester.pumpWidget(
      const WrapperApp(child: PeerSupportMaterialApp()),
    );

    await tester.pump();
    await tester.pump();
    await tester.pump();
    await tester.pump();

    final l10n = AppLocalizationsEn();

    // Simulate login
    await tester.tap(find.text(l10n.my_profile));
    await tester.pumpAndSettle();

    expect(find.byType(AuthRequiredWidget), findsOneWidget);

    if (find.byType(QuickAuthWidget).evaluate().isEmpty) {
      await tester.tap(find.text(l10n.logout_label));
      await tester.pump();
    }

    expect(find.byType(QuickAuthWidget), findsOneWidget);
  });

  testWidgets("screenReaderTest", (tester) async {
    await tester.pumpWidget(
      const WrapperApp(child: PeerSupportMaterialApp()),
    );

    final l10n = AppLocalizationsEn();

    await tester.tap(find.text(l10n.my_chats));
    await tester.pump();
    await takeScreenShot(binding, tester, l10n.my_chats);
    expect(find.byType(AuthRequiredWidget), findsAny);

    await tester.tap(find.text(l10n.my_profile).first);
    await tester.pump();
    await takeScreenShot(binding, tester, l10n.my_profile);
    expect(find.byType(AuthRequiredWidget), findsAny);

    await tester.tap(find.text(l10n.supporters).first);
    await tester.pump();

    await takeScreenShot(binding, tester, l10n.supporters);
    expect(find.byType(DiscoverPage), findsOneWidget);
  });
}
