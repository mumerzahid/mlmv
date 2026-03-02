import 'dart:math';

import 'package:flutter/widgets.dart';

class DelayedWidget extends StatelessWidget {
  DelayedWidget({super.key, required this.widget_builder});

  final Widget Function() widget_builder;

  final Future<dynamic> delay =
      Future.delayed(Duration(milliseconds: Random().nextInt(100)));

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return FutureBuilder(
      future: delay,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return widget_builder();
        } else {
          return const SizedBox(height: 64);
        }
      },
    );
  }
}
