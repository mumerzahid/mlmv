import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/admin/user_management.dart';
import 'package:peer_support_mlmv/routing/go_router.dart';
import 'package:peer_support_mlmv/state/kpi.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/big_back_button.dart';
import 'package:peer_support_mlmv/widgets/max_content_width_container.dart';

/// Admin Console page that displays system-wide analytics
class AdminConsolePage extends ConsumerWidget {
  const AdminConsolePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      type: MaterialType.transparency,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Use two-column layout on larger screens
          final useTwoColumns = constraints.maxWidth >= 900;

          if (useTwoColumns) {
            return ListView(
              padding: AppTheme.pagePaddingScrollable,
              children: [
                const _KpiHeader(),
                const SizedBox(height: 24),
                MaxWidthContent(
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left column: User Management
                      const Expanded(
                        flex: 5,
                        child: UserManagementCard(),
                      ),
                      const SizedBox(width: 24),
                      // Right column: KPIs
                      Expanded(
                        flex: 5,
                        child: Column(
                          children: [
                            _AnalyticsCard.newChatsCreated(),
                            SizedBox(height: 16),
                            _AnalyticsCard.usersStartingChats(),
                            SizedBox(height: 16),
                            _AnalyticsCard.chatsWithActivity(),
                            SizedBox(height: 16),
                            _AnalyticsCard.usersContinuingChats(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.bottomSpacing),
              ],
            );
          }

          // Single column layout on mobile
          return ListView(
            padding: AppTheme.pagePaddingScrollable,
            children: [
              const _KpiHeader(),
              const SizedBox(height: 24),
              ...[
                const UserManagementCard(),
                const SizedBox(height: 20),
                _AnalyticsCard.newChatsCreated(),
                const SizedBox(height: 20),
                _AnalyticsCard.usersStartingChats(),
                const SizedBox(height: 20),
                _AnalyticsCard.chatsWithActivity(),
                const SizedBox(height: 20),
                _AnalyticsCard.usersContinuingChats(),
                const SizedBox(height: AppTheme.bottomSpacing),
              ].map(
                (e) => MaxWidthContent(e),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _KpiHeader extends StatelessWidget {
  const _KpiHeader();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      explicitChildNodes: true,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.only(right: 80),
              child: BigBackButton(
                iconSize: 32,
                onBackPressed: () {
                  context.goNamed(NamedRoute.edit_profile.name);
                },
              ),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 80),
              child: Semantics(
                header: true, // Mark as a heading for navigation
                child: Text(
                  context.l10n.admin_console_title,
                  style: context.titleStyle,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _AnalyticsType {
  newChats,
  usersStarting,
  chatsActivity,
  usersContinuing,
}

/// Reusable analytics card widget that displays monthly KPI data
class _AnalyticsCard extends ConsumerWidget {
  final _AnalyticsType type;
  final ProviderListenable<AsyncValue<Map<String, int>>> dataProvider;

  _AnalyticsCard.newChatsCreated()
      : type = _AnalyticsType.newChats,
        dataProvider = newChatsPerMonthProvider;

  _AnalyticsCard.usersStartingChats()
      : type = _AnalyticsType.usersStarting,
        dataProvider = newChatUsersPerMonthProvider;

  _AnalyticsCard.chatsWithActivity()
      : type = _AnalyticsType.chatsActivity,
        dataProvider = modifiedChatsPerMonthProvider;

  _AnalyticsCard.usersContinuingChats()
      : type = _AnalyticsType.usersContinuing,
        dataProvider = continuingUsersPerMonthProvider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(dataProvider);

    // Determine strings and icon based on type
    final (IconData icon, String title, String description) = switch (type) {
      _AnalyticsType.newChats => (
          Icons.add_comment_outlined,
          context.l10n.admin_kpi_new_chats_title,
          context.l10n.admin_kpi_new_chats_desc
        ),
      _AnalyticsType.usersStarting => (
          Icons.person_add_outlined,
          context.l10n.admin_kpi_new_users_title,
          context.l10n.admin_kpi_new_users_desc
        ),
      _AnalyticsType.chatsActivity => (
          Icons.message_outlined,
          context.l10n.admin_kpi_active_chats_title,
          context.l10n.admin_kpi_active_chats_desc
        ),
      _AnalyticsType.usersContinuing => (
          Icons.people_outline,
          context.l10n.admin_kpi_active_users_title,
          context.l10n.admin_kpi_active_users_desc
        ),
    };

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Merge icon and title so they are read as one element
            MergeSemantics(
              child: Row(
                children: [
                  Icon(
                    icon,
                    color: context.theme.colorScheme.primary,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: context.headlineStyle,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            dataAsync.when(
              data: (data) => Column(
                children: data.entries
                    .map(
                      (entry) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        // Merge semantics for the data row (e.g., "January: 5")
                        // prevents user from having to swipe twice per row.
                        child: MergeSemantics(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                entry.key,
                                style: context.largeLabelStyle,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: context
                                      .theme.colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  entry.value.toString(),
                                  style: context.largeLabelStyle.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: context
                                        .theme.colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              loading: () => Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Semantics(
                    label: 'Loading statistics',
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
              error: (error, stack) => Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  context.l10n.admin_data_error(error.toString()),
                  style: TextStyle(
                    color: context.theme.colorScheme.error,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Merge description text with its icon
            MergeSemantics(
              child: Container(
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
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        description,
                        style: context.theme.textTheme.bodySmall?.copyWith(
                          color: context.theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
