import 'package:flutter_test/flutter_test.dart';

//typesafe version of expect
void expectT<T>(T actual, T expected, {String? reason}) {
  expect(actual, expected, reason: reason);
}
