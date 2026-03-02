import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/state/user.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class LoadingLogo extends HookConsumerWidget {
  const LoadingLogo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded =
        ref.watch(supportersProvider.select((value) => value.hasValue));
    final rotateImg =
        useAnimationController(duration: const Duration(seconds: 2))..repeat();
    final theme = Theme.of(context);

    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 64),
        child: AnimatedBuilder(
          animation: rotateImg,
          builder: (_, child) => Transform.rotate(
            angle: loaded ? 0 : rotateImg.value * 2 * pi,
            child: child,
          ),
          child: SvgPicture.asset(
            loaded ? theme.svgLogoAsset : theme.yinYangAsset,
          ),
        ),
      ),
    );
  }
}
