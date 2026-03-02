import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/forum/model/content.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class EditData {
  final String id;
  final ContentType type;

  const EditData(this.id, this.type);
}

final activeEditProvider = StateProvider<EditData?>((ref) => null);

class EditButton extends ConsumerWidget {
  final String contentId;
  final ContentType contentType;
  final bool isEditing;
  final TextEditingController? editController;

  const EditButton({
    super.key,
    required this.contentId,
    required this.contentType,
    required this.isEditing,
    this.editController,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void handleEdit() {
      if (isEditing) {
        ref.read(activeEditProvider.notifier).state = null;
        editController?.clear();
      } else {
        ref.read(activeEditProvider.notifier).state =
            EditData(contentId, contentType);
      }
    }

    final isPost = contentType == ContentType.post;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0),
      child: ButtonSemantics(
        label: isEditing
            ? context.l10n.edit_button_cancel_label
            : (isPost
                ? context.l10n.edit_post_label
                : context.l10n.edit_response_label),
        action: isEditing
            ? context.l10n.edit_button_cancel_action
            : context.l10n.edit_action,
        onTap: handleEdit,
        child: SizedBox(
          width: 32,
          height: 32,
          child: IconButton(
            icon: Icon(
              isEditing ? Icons.cancel_outlined : Icons.edit_outlined,
              color: context.theme.colorScheme.onTertiary,
            ),
            onPressed: handleEdit,
            splashRadius: 18,
            padding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }
}
