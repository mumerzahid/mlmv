import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/state/filters.dart';

class SearchFilterWidget extends ConsumerWidget {
  const SearchFilterWidget({
    super.key,
    required this.controller,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final bool autofocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    InputBorder? underlineBorderStyle = theme.inputDecorationTheme.border;

    return TextField(
      controller: controller,
      autofocus: autofocus,
      cursorColor: theme.colorScheme.onSurface,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: "Search",
        border: underlineBorderStyle,
        enabledBorder: underlineBorderStyle,
        focusedBorder: underlineBorderStyle,
      ),
      onChanged: (value) {
        ref.read(discoverFilterProvider.notifier).updateSearchQuery(value);
      },
    );
  }
}
