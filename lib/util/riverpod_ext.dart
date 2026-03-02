import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/util/functional.dart';

import 'package:peer_support_mlmv/widgets/CustomTraceWidget.dart';

extension AsyncValueWidget<T> on AsyncValue<T> {
  //runs the function if data exists, otherwise:
  //if error, shows custom error widget
  //if loading, shows circular loading widget
  Widget widgetWhen(Widget Function(T) data, {Widget Function()? loading}) {
    return when(
      // skipLoadingOnReload: true,
      data: data,
      error: (err, stack) => CustomTraceWidget(err, stackTrace: stack),
      loading:
          loading ?? () => const Center(child: CircularProgressIndicator()),
    );
  }

  Widget sliverWhen(Widget Function(T) data, {Widget Function()? loading}) {
    return when(
      skipLoadingOnReload: true,
      data: data,
      error: (err, stack) =>
          SliverToBoxAdapter(child: CustomTraceWidget(err, stackTrace: stack)),
      loading: loading ??
          () => const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator()),
              ),
    );
  }
}

extension AsyncProviderExt<Input> on ProviderListenable<AsyncValue<Input>> {
  //listen to when the data value changes, ignore loading and error
  ProviderListenable<Output?> selectWhenData<Output>(
    Output Function(Input data) selector,
  ) {
    return select((value) => value.value?.call<Output>(selector));
  }
}
