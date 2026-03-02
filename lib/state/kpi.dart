import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/state/db.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/kpi.req.gql.dart';

/// Provider for fetching new chats created per month (admin only)
final newChatsPerMonthProvider = FutureProvider<Map<String, int>>((ref) async {
  try {
    final client = await ref.watch(ferryClientProvider.future);
    final now = DateTime.now();
    final result = <String, int>{};

    // Get last 6 months of data
    for (int i = 0; i < 6; i++) {
      final month = now.month - i;
      final year = now.year;
      final monthStart = DateTime(year, month, 1);
      final monthEnd = DateTime(year, month + 1, 1);

      final response = await client.get(
        GAdminNewChatsInRangeReq(
          (b) => b
            ..vars.startDate.value = monthStart.toIso8601String()
            ..vars.endDate.value = monthEnd.toIso8601String(),
        ),
      );

      final count =
          response.chat_message_events_aggregate.aggregate?.count ?? 0;
      final monthName = _getMonthName(month, year);
      result[monthName] = count;
    }

    debugPrint('KPI: New chats per month: $result');
    return result;
  } catch (e, stack) {
    debugPrint('KPI: Error fetching new chats per month: $e');
    debugPrint('Stack: $stack');
    return {};
  }
});

/// Provider for fetching count of users who started a new chat per month (admin only)
final newChatUsersPerMonthProvider =
    FutureProvider<Map<String, int>>((ref) async {
  try {
    final client = await ref.watch(ferryClientProvider.future);
    final now = DateTime.now();
    final result = <String, int>{};

    // Get last 6 months of data
    for (int i = 0; i < 6; i++) {
      final month = now.month - i;
      final year = now.year;
      final monthStart = DateTime(year, month, 1);
      final monthEnd = DateTime(year, month + 1, 1);

      final response = await client.get(
        GAdminNewChatUsersInRangeReq(
          (b) => b
            ..vars.startDate.value = monthStart.toIso8601String()
            ..vars.endDate.value = monthEnd.toIso8601String(),
        ),
      );

      final count =
          response.chat_message_events_aggregate.aggregate?.count ?? 0;
      final monthName = _getMonthName(month, year);
      result[monthName] = count;
    }

    debugPrint('KPI: New chat users per month: $result');
    return result;
  } catch (e, stack) {
    debugPrint('KPI: Error fetching new chat users per month: $e');
    debugPrint('Stack: $stack');
    return {};
  }
});

String _getMonthName(int month, int year) {
  if (month <= 0) {
    month += 12;
    year -= 1;
  }
  final months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[month - 1]} $year';
}

/// Provider for fetching chats that received messages per month (admin only)
final modifiedChatsPerMonthProvider =
    FutureProvider<Map<String, int>>((ref) async {
  try {
    final client = await ref.watch(ferryClientProvider.future);
    final now = DateTime.now();
    final result = <String, int>{};

    // Get last 6 months of data
    for (int i = 0; i < 6; i++) {
      final month = now.month - i;
      final year = now.year;
      final monthStart = DateTime(year, month, 1);
      final monthEnd = DateTime(year, month + 1, 1);

      final response = await client.get(
        GAdminModifiedChatsInRangeReq(
          (b) => b
            ..vars.startDate.value = monthStart.toIso8601String()
            ..vars.endDate.value = monthEnd.toIso8601String(),
        ),
      );

      final count =
          response.chat_message_events_aggregate.aggregate?.count ?? 0;
      final monthName = _getMonthName(month, year);
      result[monthName] = count;
    }

    debugPrint('KPI: Modified chats per month: $result');
    return result;
  } catch (e, stack) {
    debugPrint('KPI: Error fetching modified chats per month: $e');
    debugPrint('Stack: $stack');
    return {};
  }
});

/// Provider for fetching count of users who sent messages in existing chats per month (admin only)
final continuingUsersPerMonthProvider =
    FutureProvider<Map<String, int>>((ref) async {
  try {
    final client = await ref.watch(ferryClientProvider.future);
    final now = DateTime.now();
    final result = <String, int>{};

    // Get last 6 months of data
    for (int i = 0; i < 6; i++) {
      final month = now.month - i;
      final year = now.year;
      final monthStart = DateTime(year, month, 1);
      final monthEnd = DateTime(year, month + 1, 1);

      final response = await client.get(
        GAdminContinuingUsersInRangeReq(
          (b) => b
            ..vars.startDate.value = monthStart.toIso8601String()
            ..vars.endDate.value = monthEnd.toIso8601String(),
        ),
      );

      final count =
          response.chat_message_events_aggregate.aggregate?.count ?? 0;
      final monthName = _getMonthName(month, year);
      result[monthName] = count;
    }

    debugPrint('KPI: Continuing users per month: $result');
    return result;
  } catch (e, stack) {
    debugPrint('KPI: Error fetching continuing users per month: $e');
    debugPrint('Stack: $stack');
    return {};
  }
});
