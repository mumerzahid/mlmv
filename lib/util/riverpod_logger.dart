import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/util/functional.dart';

class ProviderLogger extends ProviderObserver {
  const ProviderLogger();

  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    debugPrint(
      "${provider.runtimeType.toString().characters.take(64)}\n\t${prettifyValue(previousValue)} => ${prettifyValue(newValue)}",
    );
  }
}

String prettifyValue(Object? value) {
  return switch (value) {
    AsyncError() => "AsyncError(${value.error})",
    AsyncLoading() => "AsyncLoading($value)",
    AsyncValue() =>
      value.value?.toString().call((p0) => "AsyncVal($p0)") ?? value,
    _ => value
  }
      .toString()
      .characters
      .take(32)
      .toString();
}
