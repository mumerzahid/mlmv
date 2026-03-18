import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peer_support_mlmv/l10n/__generated__/l10n.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/content_input_field.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget createTestWidget(Widget child) {
    return MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en')],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: Scaffold(body: child),
    );
  }

  group('ContentInputField Accessibility', () {
    testWidgets('meets accessibility guidelines', (WidgetTester tester) async {
      final controller = TextEditingController();
      
      await tester.pumpWidget(
        createTestWidget(
          Builder(
            builder: (context) => ContentInputField(
              context: context,
              controller: controller,
              onSubmit: () {},
              mode: InputMode.comment,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify tap targets (Issue 1)
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      
      // Verify labels (Issue 2)
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      
      // Additional check for the text field label
      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.decoration?.labelText, isNotNull);
      expect(textField.decoration?.labelText, equals('Write a comment...'));

      // Additional check for button size
      final elevatedButton = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      final Size? minSize = elevatedButton.style?.minimumSize?.resolve({});
      expect(minSize?.height, greaterThanOrEqualTo(48.0));
    });
  });
}
