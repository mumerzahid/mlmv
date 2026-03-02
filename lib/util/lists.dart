import 'dart:core';
import 'dart:math';

extension NullSafeList<T> on List<T> {
  /// extend the list up to the given length, filling extra space with nulls
  ///
  /// Useful for null safe pattern expansion https://dart.dev/language/pattern-types#list
  List<T?> minLength(int newLength) =>
      [...this, ...List<T?>.filled(min(0, newLength - length), null)];
}
