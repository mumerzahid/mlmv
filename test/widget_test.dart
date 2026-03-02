// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peer_support_mlmv/main.dart';

void main() {
  testWidgets('Start app', (WidgetTester tester) async {
    // Build our app and trigger a frame.

    await Firebase.initializeApp();
    await tester.pumpWidget(const WrapperApp(child: PeerSupportMaterialApp()));
  });

  testWidgets('Test semantics', (widgetTester) async {
    await Firebase.initializeApp();
    final handle = RendererBinding.instance.ensureSemantics();
    await widgetTester.pumpWidget(
      const WrapperApp(
        child: PeerSupportMaterialApp(),
      ),
    );
    await widgetTester.pump();

    expect(find.bySemanticsLabel("Location"), findsOneWidget);

    handle.dispose();
  });
}
