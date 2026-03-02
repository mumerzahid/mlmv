import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class TestActionWidget extends StatelessWidget {
  const TestActionWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: const SizedBox(
        width: 20,
        height: 20,
      ),
    );
  }
}
