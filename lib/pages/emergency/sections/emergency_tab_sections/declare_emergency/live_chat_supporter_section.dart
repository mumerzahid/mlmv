import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/model/user.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_chat_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/declare_emergency/sms_or_email_selection_widget.dart';
import 'package:peer_support_mlmv/pages/profile/user_avatar.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class LiveChatSupporterSection extends ConsumerWidget {
  const LiveChatSupporterSection({super.key});

  void _showSupporterDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => const _LiveChatSupporterDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enableLiveChat = ref.watch(
      emergencyPlanStateProvider.select((s) => s.enableLiveChat),
    );
    final selectedIds = ref.watch(
      emergencyPlanStateProvider.select((s) => s.selectedLiveChatSupporterIds),
    );
    final notifier = ref.read(emergencyPlanStateProvider.notifier);
    final supportersAsync = ref.watch(availableEmergencyChatSupportersProvider);

    final selectedNames = supportersAsync.maybeWhen(
      data: (supporters) => supporters
          .where((s) => selectedIds.contains(s.uuid.value))
          .map((s) => s.name)
          .toList(),
      orElse: () => <String>[],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SmsOrEmailSelectionWidget(
          text: 'LIVE CHAT',
          semanticLabel: 'Enable live chat with support workers',
          value: enableLiveChat,
          onChanged: (val) {
            final enabled = val ?? false;
            notifier.toggleLiveChat(value: enabled);
            if (enabled) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) {
                  _showSupporterDialog(context);
                }
              });
            }
          },
        ),
        if (enableLiveChat) ...[
          const SizedBox(height: 12),
          Material(
            color: AppTheme.emergencyPlanColor.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: () => _showSupporterDialog(context),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedIds.isEmpty
                                ? 'Select support workers'
                                : '${selectedIds.length} support worker${selectedIds.length == 1 ? '' : 's'} selected',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          if (selectedNames.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              selectedNames.join(', '),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: AppTheme.emergencyPlanColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (selectedIds.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Select at least one support worker to enable live chat.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.orange.shade800,
                  ),
            ),
          ],
        ],
      ],
    );
  }
}

class _LiveChatSupporterDialog extends HookConsumerWidget {
  const _LiveChatSupporterDialog();

  List<User> _filterSupporters(List<User> supporters, String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return supporters;
    return supporters
        .where((s) => s.name.toLowerCase().contains(trimmed))
        .toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchController = useTextEditingController();
    final searchQuery = useState('');
    final selectedIds = ref.watch(
      emergencyPlanStateProvider.select((s) => s.selectedLiveChatSupporterIds),
    );
    final notifier = ref.read(emergencyPlanStateProvider.notifier);
    final supportersAsync = ref.watch(availableEmergencyChatSupportersProvider);

    return Dialog(
      surfaceTintColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: MediaQuery.sizeOf(context).height * 0.65,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Select support workers',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  CloseButton(
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Same support workers as on the Supporters page. Invited '
                'supporters receive a push notification and can coordinate '
                'with you in real time.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: 'Search support workers',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: searchQuery.value.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            searchController.clear();
                            searchQuery.value = '';
                          },
                        ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppTheme.emergencyPlanColor.withValues(alpha: 0.4),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppTheme.emergencyPlanColor,
                      width: 1.5,
                    ),
                  ),
                ),
                onChanged: (value) => searchQuery.value = value,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: supportersAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(
                    child: Text(
                      'Could not load supporters.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                  data: (supporters) {
                    if (supporters.isEmpty) {
                      return Center(
                        child: Text(
                          'No support workers on the Supporters page right '
                          'now. Check Discover filters or try again later.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      );
                    }

                    final filtered =
                        _filterSupporters(supporters, searchQuery.value);
                    if (filtered.isEmpty) {
                      return Center(
                        child: Text(
                          'No support workers match your search.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      );
                    }

                    return ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final supporter = filtered[index];
                        return _SupporterTile(
                          supporter: supporter,
                          isSelected:
                              selectedIds.contains(supporter.uuid.value),
                          onToggle: () => notifier.toggleLiveChatSupporter(
                            supporterId: supporter.uuid.value,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: SizedBox(
                  width: 160,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.emergencyPlanColor,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Add'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SupporterTile extends StatelessWidget {
  const _SupporterTile({
    required this.supporter,
    required this.isSelected,
    required this.onToggle,
  });

  final User supporter;
  final bool isSelected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? AppTheme.emergencyPlanColor.withValues(alpha: 0.12)
          : Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              UserAvatar(userId: supporter.uuid, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  supporter.name,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              Checkbox(
                value: isSelected,
                onChanged: (_) => onToggle(),
                activeColor: AppTheme.emergencyPlanColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
