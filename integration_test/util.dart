import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

Future<void> takeScreenShot(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  String screenShotName,
) async {
  if (!kIsWeb && Platform.isAndroid) {
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();
  }
  await binding.takeScreenshot(screenShotName);
}
