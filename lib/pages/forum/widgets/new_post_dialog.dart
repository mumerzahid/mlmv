import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/discover/filter_tags_categorised.dart';
import 'package:peer_support_mlmv/pages/forum/state/forum_state.dart';
import 'package:peer_support_mlmv/model/tag.dart';
import 'package:peer_support_mlmv/model/location.dart';
import 'package:peer_support_mlmv/widgets/location/LocationSelectorButton.dart';

class NewPostDialog extends HookConsumerWidget {
  const NewPostDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titleController = useTextEditingController();
    final contentController = useTextEditingController();
    final selectedTags = useState<List<Tag>>([]);
    final selectedLocation = useState<Location?>(null);

    void submitPost() {
      final title = titleController.text;
      final content = contentController.text;

      if (title.isEmpty || content.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please fill in both title and content'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      ref.read(forumProvider.notifier).createPost(
            content: content,
            title: title,
            tags: selectedTags.value,
            location: selectedLocation.value,
          );
    }

    return AnimatedDialog(
      child: AlertDialog(
        insetPadding: EdgeInsets.only(
          left: MediaQuery.of(context).size.width > 864 ? 96 : 0,
        ),
        title: const Text('New Post'),
        content: SingleChildScrollView(
          child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.67,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                  controller: titleController,
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Content',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 8,
                  controller: contentController,
                ),
                const SizedBox(height: 16),
                const Text('Location and Tags:'),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.start,
                  spacing: 8,
                  runSpacing: 16,
                  children: [
                    LocationSelectorButton(
                      currentLocation: selectedLocation.value,
                      onLocationChanged: (location) {
                        selectedLocation.value = location;
                      },
                      label: context.l10n.profile_location_hinttext,
                    ),
                    for (var category
                        in (TagCategory.values.toList()
                          ..sort((a, b) => a.compareTo(b))))
                      TagsCategorised(
                        category: category,
                        selectedTags: selectedTags.value,
                        onTagsChanged: (tags) {
                          selectedTags.value = tags;
                        },
                      ),
                    const SizedBox(
                      width: double.infinity,
                      height: 0,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: Semantics(
              // onTapHint customizes the "Double tap to..." message
              onTapHint: 'cancel creating post',
              child: const Text('Cancel'),
            ),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          FilledButton(
            child: Semantics(
              // Result: "Submit, Button. Double tap to submit new post."
              onTapHint: 'submit new post',
              child: const Text('Submit'),
            ),
            onPressed: () {
              submitPost();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

class AnimatedDialog extends StatelessWidget {
  final Widget child;

  const AnimatedDialog({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0.0, 20.0 * (1.0 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: child,
        ),
      ),
    );
  }
}
