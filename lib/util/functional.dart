extension NullUtil<T> on T {
  /// Returns the result of applying [f] to this [T] value.
  /// Useful for chaining together multiple null checks.
  R call<R>(R Function(T) f) => f(this);
}
