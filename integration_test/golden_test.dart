import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peer_support_mlmv/main.dart';
import 'package:peer_support_mlmv/pages/discover/discover_page.dart';

void main() {
  // IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Golden home page', (WidgetTester tester) async {
    final semanticsHandle = RendererBinding.instance.ensureSemantics();
    const peerSupportWrapperApp = WrapperApp(child: PeerSupportMaterialApp());
    await tester.pumpWidget(peerSupportWrapperApp);

    await expectLater(
      find.byWidget(peerSupportWrapperApp),
      matchesGoldenFile('home_page.png'),
    );

    semanticsHandle.dispose();
  });

  testWidgets("discover list", (widgetTester) async {
    await widgetTester.pumpWidget(
      const WrapperApp(
        child: CustomScrollView(primary: true, slivers: [SupportersList()]),
      ),
    );

    await expectLater(
      find.byType(SupportersList),
      matchesGoldenFile('supporterslist.png'),
    );
  });
}
