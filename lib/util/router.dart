import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:peer_support_mlmv/routing/go_router.dart';
import 'package:peer_support_mlmv/util/functional.dart';

Map<String, String> flattenMap(List<Map<String, String>> nestedMap) =>
    {for (final val in nestedMap) ...val};

Map<String, String> flattenParams(List<NamedParam> params) =>
    params.map((param) => param.toParams()).toList().call(flattenMap);

extension TypedRouterCtx on BuildContext {
  void pushTyped(NamedRoute route, {List<NamedParam>? params}) {
    pushNamed<void>(
      route.name,
      pathParameters: flattenParams(params ?? []),
    );
  }

  void goTyped(NamedRoute route, {List<NamedParam>? params}) {
    goNamed(
      route.name,
      pathParameters: flattenParams(params ?? []),
    );
  }
}

extension TypedRouter on GoRouter {
  void pushTyped(NamedRoute route, {List<NamedParam>? params}) {
    pushNamed<void>(
      route.name,
      pathParameters: flattenParams(params ?? []),
    );
  }

  void goTyped(NamedRoute route, {List<NamedParam>? params}) {
    goNamed(
      route.name,
      pathParameters: flattenParams(params ?? []),
    );
  }
}
