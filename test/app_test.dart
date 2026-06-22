import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peer_support_mlmv/l10n/__generated__/l10n_en.dart';
import 'package:peer_support_mlmv/main.dart';
import 'package:peer_support_mlmv/model/tag.dart';

void main() async {
  testWidgets('Supporter List Filter Functionality Test',
      (WidgetTester tester) async {
    await Firebase.initializeApp();
    await tester.pumpWidget(
      const WrapperApp(
        child: PeerSupportMaterialApp(),
      ),
    );

    final l10n = AppLocalizationsEn();

    // Simulate selecting multiple tags
    var tags = TagCategory.values;
    for (var category in tags) {
      tester.printToConsole("$category");
      await tester.tap(find.text(category.getLabel(l10n)));
      await tester.pump();
      await tester.tap(find.text(category.tags.first.getLabel(l10n)));
      await tester.tap(find.text(l10n.ok));
      await tester.pump();
      await tester.pump(Durations.medium1);
    }

    await tester.tap(find.text(l10n.clear_filters));
    await tester.pump();
  });
}
