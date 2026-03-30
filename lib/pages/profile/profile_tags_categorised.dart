import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/tag.dart';
import 'package:peer_support_mlmv/state/edit_user.dart';
import 'package:peer_support_mlmv/util/riverpod_ext.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/IconFilterChip.dart';

class EditProfileTags extends ConsumerWidget {
  final TagCategory category;

  const EditProfileTags({required this.category, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userTags = ref.watch(
          currentUserProvider.selectWhenData(
            (user) => user?.tags,
          ),
        ) ??
        [];

    final tagsInCategory = category.tags;

    final selectedTagsInCategory = tagsInCategory.where((tag) {
      return userTags.contains(tag);
    }).isNotEmpty;

    showEditProfileTagsDialog() => showDialog<void>(
          context: context,
          builder: (_) => EditProfileTagsDialog(category: category),
        );

    return ButtonSemantics(
      label: context.l10n.profile_tags_semantics,
      action: context.l10n.profile_tags_show_dialog,
      onTap: showEditProfileTagsDialog,
      child: IconFilterChip(
        icon: Icon(category.icon),
        label: Text(
          category.getLabel(context.l10n),
          style: context.largeLabelStyle,
        ),
        selected: selectedTagsInCategory,
        onSelected: (selected) => {showEditProfileTagsDialog()},
      ),
    );
  }
}

class ShowPostTagsDialog extends ConsumerWidget {
  final List<Tag> tags;

  const ShowPostTagsDialog({required this.tags, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dialog(
      child: GestureDetector(
        // Intercept taps at the container level to prevent them from propagating
        onTap: () {},
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 512),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: Text(
                        context.l10n.profile_tags,
                        style: context.headlineStyle,
                      ),
                    ),
                    const Spacer(),
                    CloseButton(
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: AppTheme.pagePadding,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: tags
                          .map(
                            (tag) => GestureDetector(
                              // Prevent tap events from propagating
                              onTap: () {},
                              child: Chip(
                                label: Text(
                                  tag.tagID,
                                  style: context.largeLabelStyle.copyWith(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.color
                                        ?.withOpacity(0.8),
                                  ),
                                ),
                                padding: EdgeInsets.zero,
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .secondary
                                    .withOpacity(0.1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(context.l10n.ok),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EditProfileTagsDialog extends ConsumerWidget {
  final TagCategory category;

  const EditProfileTagsDialog({required this.category, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Retrieve the current user's tags
    var userDraft = ref.watch(currentUserProvider).value;
    var userTags = userDraft?.tags ?? [];

    var categoryTags = category.tags;

    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 512),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Text(
                      context.l10n.profile_tags,
                      style: context.headlineStyle,
                    ),
                  ),
                  const Spacer(),
                  CloseButton(
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Padding(
                  padding: AppTheme.pagePadding,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: categoryTags
                        .map(
                          (tag) => _FilterTagItem(
                            tag: tag,
                            selected: userTags.contains(tag),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(context.l10n.ok),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterTagItem extends ConsumerWidget {
  const _FilterTagItem({required this.tag, required this.selected});

  final Tag tag;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void toggleTag() {
      ref
          .read(userDraftProvider.notifier)
          .set_tag(tag, !selected); // Toggle the tag state
    }

    return ButtonSemantics(
      label: "${tag.getLabel(context.l10n)} Tag",
      selected: selected,
      onTap: () {
        toggleTag();
      },
      child: FilterChip(
        selected: selected,
        onSelected: (_) {
          toggleTag();
        },
        label: Text(
          tag.getLabel(context.l10n),
          style: context.largeLabelStyle,
        ),
      ),
    );
  }
}
