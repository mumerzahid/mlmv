import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/admin_users.data.gql.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/admin_users.req.gql.dart';
import 'package:peer_support_mlmv/db/client.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/state/db.dart';
import 'package:peer_support_mlmv/util/theme.dart';

const _adminUsersPageSize = 500;

Future<List<GAdminListUsersData_users>> _fetchAllAdminUsers(
  GraphQlClient client,
) async {
  final allUsers = <GAdminListUsersData_users>[];
  var offset = 0;

  while (true) {
    final response = await client.get(
      GAdminListUsersReq(
        (b) => b
          ..vars.limit = _adminUsersPageSize
          ..vars.offset = offset,
      ),
    );

    final page = response.users;
    allUsers.addAll(page);

    if (page.length < _adminUsersPageSize) {
      break;
    }

    offset += _adminUsersPageSize;
  }

  return allUsers;
}

/// Provider for the list of all users
final adminUsersProvider =
    FutureProvider<List<GAdminListUsersData_users>>((ref) async {
  final client = await ref.watch(ferryClientProvider.future);
  return _fetchAllAdminUsers(client);
});

/// Persist search input so it survives rebuilds/layout changes
final adminUserSearchTextProvider = StateProvider<String>((ref) => '');

/// Track which users are currently being updated
final updatingUsersProvider = StateProvider<Set<String>>((ref) => {});

/// User Management Card for admin console
/// Allows admins to manage moderator and verified status for users
class UserManagementCard extends ConsumerStatefulWidget {
  const UserManagementCard({super.key});

  @override
  ConsumerState<UserManagementCard> createState() => _UserManagementCardState();
}

class _UserManagementCardState extends ConsumerState<UserManagementCard> {
  late final TextEditingController _searchController;
  String _lastKnownGoodValue = '';
  bool _isRestoringText = false;
  DateTime? _lastUserInputTime;

  @override
  void initState() {
    super.initState();
    final initialText = ref.read(adminUserSearchTextProvider);
    _lastKnownGoodValue = initialText;
    debugPrint('DEBUG: ===== initState called with text: "$initialText" =====');
    _searchController = TextEditingController(text: initialText);

    _searchController.addListener(() {
      if (_isRestoringText) return;

      final currentText = _searchController.text;
      debugPrint('DEBUG: Controller text changed to: "$currentText"');

      // If text becomes empty but we have a non-empty provider value
      if (currentText.isEmpty && _lastKnownGoodValue.isNotEmpty) {
        final providerValue = ref.read(adminUserSearchTextProvider);

        // Only block if:
        // 1. Provider has non-empty text
        // 2. Last input was very recent (< 100ms ago) - indicating this is the bug, not user action
        if (providerValue.isNotEmpty &&
            _lastUserInputTime != null &&
            DateTime.now().difference(_lastUserInputTime!).inMilliseconds <
                100) {
          debugPrint(
              'DEBUG: BLOCKING SUSPICIOUS EMPTY! Restoring to: "$providerValue"',);
          _isRestoringText = true;
          _searchController.text = providerValue;
          _searchController.selection =
              TextSelection.collapsed(offset: providerValue.length);
          _isRestoringText = false;
          return;
        }
      }

      _lastKnownGoodValue = currentText;

      if (currentText.isEmpty) {
        debugPrint('DEBUG: Controller became EMPTY! Stack trace:');
        debugPrintStack();
      }
    });
  }

  @override
  void dispose() {
    debugPrint('DEBUG: ===== dispose called =====');
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint(
        'DEBUG: build called, controller text: "${_searchController.text}"',);
    final usersAsync = ref.watch(adminUsersProvider);
    // DON'T watch the provider - use controller's text directly
    final searchQuery = _searchController.text.toLowerCase();
    debugPrint('DEBUG: searchQuery from controller: "$searchQuery"');

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.admin_panel_settings_outlined,
                  color: context.theme.colorScheme.primary,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    header: true, // Mark as a section header
                    child: Text(
                      context.l10n.admin_user_management_title,
                      style: context.headlineStyle,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              // decoration: BoxDecoration(
              //   color: context.theme.colorScheme.surfaceVariant,
              //   borderRadius: BorderRadius.circular(8),
              // ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 18,
                    color: context.theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      context.l10n.admin_user_management_logout_hint,
                      style: context.theme.textTheme.bodySmall?.copyWith(
                        color: context.theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: AutofillGroup(
                child: Semantics(
                  label: context.l10n.admin_search_placeholder,
                  textField: true,
                  child: TextField(
                    key: const ValueKey('user_search_field'),
                    controller: _searchController,
                    autocorrect: false,
                    enableSuggestions: false,
                    autofillHints: const [],
                    textInputAction: TextInputAction.search,
                    keyboardType: TextInputType.text,
                    textAlignVertical: TextAlignVertical.center,
                    onChanged: (value) {
                      _lastUserInputTime = DateTime.now();
                      debugPrint(
                          'DEBUG: onChanged called with value: "$value"',);
                      if (value.isEmpty && _searchController.text.isNotEmpty) {
                        debugPrint('DEBUG: UNEXPECTED EMPTY! Stack trace:');
                        debugPrintStack();
                      }
                      final oldProviderValue =
                          ref.read(adminUserSearchTextProvider);
                      debugPrint(
                          'DEBUG: oldProviderValue: "$oldProviderValue"',);
                      ref.read(adminUserSearchTextProvider.notifier).state =
                          value;
                      debugPrint('DEBUG: Provider updated to: "$value"');
                      // Defer setState to after current frame to avoid interrupting input
                      SchedulerBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          setState(() {});
                        }
                      });
                    },
                    decoration: InputDecoration(
                      hintText: context.l10n.admin_search_placeholder,
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 20),
                              tooltip: 'Clear search', // Added tooltip
                              onPressed: () {
                                _searchController.clear();
                                ref
                                    .read(adminUserSearchTextProvider.notifier)
                                    .state = '';
                                SchedulerBinding.instance
                                    .addPostFrameCallback((_) {
                                  if (mounted) {
                                    setState(() {});
                                  }
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      isDense: false,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            usersAsync.when(
              data: (users) {
                final filteredUsers = users.where((user) {
                  if (user.is_admin) return false;
                  final name = user.name;
                  if (name == null || name.isEmpty) return false;
                  if (name.toLowerCase() == 'unknown') return false;

                  if (searchQuery.isNotEmpty) {
                    return name.toLowerCase().contains(searchQuery);
                  }

                  return true;
                }).toList();

                if (filteredUsers.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: Text(
                        searchQuery.isEmpty
                            ? context.l10n.admin_no_users_found
                            : context.l10n.admin_no_users_match,
                        style: context.theme.textTheme.bodyMedium?.copyWith(
                          color: context.theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header row
                    Semantics(
                      label: 'User list headers',
                      container: true,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(12, 14, 0, 14),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.08),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                context.l10n.admin_header_user,
                                style: context.theme.textTheme.labelLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ),
                            SizedBox(
                              width: 80,
                              child: Text(
                                context.l10n.admin_header_moderator,
                                style: context.theme.textTheme.labelMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            SizedBox(
                              width: 80,
                              child: Text(
                                context.l10n.admin_header_verified,
                                style: context.theme.textTheme.labelMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ...filteredUsers.asMap().entries.map(
                          (entry) => _UserToggleRow(
                            key: ValueKey(entry.value.id.value),
                            user: entry.value,
                            isEvenRow: entry.key % 2 == 0,
                          ),
                        ),
                  ],
                );
              },
              loading: () => Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Semantics(
                    label: 'Loading users',
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
              error: (error, stack) => Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  context.l10n.admin_error_loading_users(error.toString()),
                  style: TextStyle(
                    color: context.theme.colorScheme.error,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserToggleRow extends ConsumerWidget {
  final GAdminListUsersData_users user;
  final bool isEvenRow;

  const _UserToggleRow({
    super.key,
    required this.user,
    required this.isEvenRow,
  });

  Future<void> _toggleModStatus(
    WidgetRef ref,
    BuildContext context,
    bool newValue,
  ) async {
    final userId = user.id.value;
    final updateKey = 'mod_$userId';
    final userName = user.name ?? context.l10n.generic_user_label;

    ref
        .read(updatingUsersProvider.notifier)
        .update((state) => {...state, updateKey});

    try {
      final client = await ref.read(ferryClientProvider.future);

      await client.get(
        GAdminUpdateUserModStatusReq(
          (b) => b
            ..vars.user_id.value = userId
            ..vars.is_mod = newValue,
        ),
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              newValue
                  ? context.l10n.admin_mod_status_added(userName)
                  : context.l10n.admin_mod_status_removed(userName),
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
        ref.invalidate(adminUsersProvider);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.admin_mod_status_error(e.toString()),
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      ref.read(updatingUsersProvider.notifier).update((state) {
        final newState = {...state};
        newState.remove(updateKey);
        return newState;
      });
    }
  }

  Future<void> _toggleVerifiedStatus(
    WidgetRef ref,
    BuildContext context,
    bool newValue,
  ) async {
    final userId = user.id.value;
    final updateKey = 'verified_$userId';
    final userName = user.name ?? context.l10n.generic_user_label;

    ref
        .read(updatingUsersProvider.notifier)
        .update((state) => {...state, updateKey});

    try {
      final client = await ref.read(ferryClientProvider.future);

      await client.get(
        GAdminUpdateUserVerifiedStatusReq(
          (b) => b
            ..vars.user_id.value = userId
            ..vars.is_qualified = newValue,
        ),
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              newValue
                  ? context.l10n.admin_verified_status_added(userName)
                  : context.l10n.admin_verified_status_removed(userName),
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
        ref.invalidate(adminUsersProvider);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.admin_verified_status_error(e.toString()),
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      ref.read(updatingUsersProvider.notifier).update((state) {
        final newState = {...state};
        newState.remove(updateKey);
        return newState;
      });
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = user.id.value;
    final userName = user.name ?? context.l10n.unknown_user;
    final updatingUsers = ref.watch(updatingUsersProvider);

    final isUpdatingMod = updatingUsers.contains('mod_$userId');
    final isUpdatingVerified = updatingUsers.contains('verified_$userId');

    return Container(
      height: 48,
      padding: const EdgeInsets.only(
        left: 12,
      ),
      decoration: BoxDecoration(
        color: !isEvenRow ? Colors.black.withValues(alpha:0.08) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              userName,
              style: context.largeLabelStyle,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
          SizedBox(
            width: 80,
            child: _CompactSwitch(
              key: ValueKey('mod_$userId'),
              value: user.is_mod,
              isUpdating: isUpdatingMod,
              // Semantic label specifically describes WHO is being modified
              semanticLabel: context.l10n.admin_acc_mod_status_label(userName),
              onChanged: isUpdatingMod
                  ? null
                  : (val) => _toggleModStatus(ref, context, val),
            ),
          ),
          SizedBox(
            width: 80,
            child: _CompactSwitch(
              key: ValueKey('verified_$userId'),
              value: user.is_qualified,
              isUpdating: isUpdatingVerified,
              // Semantic label specifically describes WHO is being modified
              semanticLabel:
                  context.l10n.admin_acc_verified_status_label(userName),
              onChanged: isUpdatingVerified
                  ? null
                  : (val) => _toggleVerifiedStatus(ref, context, val),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact switch with loading indicator and accessibility support
class _CompactSwitch extends StatelessWidget {
  final bool value;
  final bool isUpdating;
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;

  const _CompactSwitch({
    super.key,
    required this.value,
    required this.isUpdating,
    required this.onChanged,
    required this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    if (isUpdating) {
      return Center(
        child: SizedBox(
          width: 16,
          height: 16,
          child: Semantics(
            label: 'Loading',
            child: const CircularProgressIndicator(
              strokeWidth: 2,
            ),
          ),
        ),
      );
    }

    return Center(
      // Merge semantics so the label is read with the switch state
      child: Semantics(
        label: semanticLabel,
        child: Switch(
          value: value,
          onChanged: onChanged,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}
