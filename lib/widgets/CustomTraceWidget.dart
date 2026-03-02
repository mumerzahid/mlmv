import 'package:flutter/material.dart';

class CustomTraceWidget extends StatelessWidget {
  final Object error;
  final StackTrace? stackTrace;

  const CustomTraceWidget(this.error, {super.key, this.stackTrace});

  @override
  Widget build(BuildContext context) {
    final parsedStackTrace = stackTrace
        ?.toString()
        .split('\n')
        .where((line) => line.contains("peer_support_mlmv"))
        .join('\n');

    return Container(
      decoration: BoxDecoration(color: Colors.red.shade900),
      child: Text(
        "ERR:\n$error\n\nTRACE:\n$parsedStackTrace",
        style: const TextStyle(color: Colors.white),
      ),
    );
  }
}
