import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
// import 'package:peer_support_mlmv/pages/emergency/model/emergency_advice.dart';
// import 'package:peer_support_mlmv/pages/emergency/providers/emergency_advice_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/routing/go_router.dart';
import 'package:peer_support_mlmv/util/router.dart';
import 'package:peer_support_mlmv/widgets/common_elevated_button.dart';
import 'package:peer_support_mlmv/widgets/constrained_action_button.dart';
// import 'package:peer_support_mlmv/widgets/loading_shimmer.dart';

class AdviceSection extends ConsumerWidget {
  const AdviceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(emergencyPlanStateProvider);
    // final selectedIncident = uiState.selectedIncident;
    // final adviceAsync = ref.watch(emergencyAdviceProvider);

    // if (selectedIncident.isEmpty) {
    //   return Center(
    //     child: Text(
    //       context.l10n.select_type_above_to_see_advice,
    //       style: Theme.of(context).textTheme.bodySmall,
    //     ),
    //   );
    // }

    return Column(
      children: [
        /// Just hide this section for now by clioent post
        // adviceAsync.when(
        //   data: (advice) {
        //     if (advice == null) return const SizedBox.shrink();
        //     return _AdviceContent(advice: advice);
        //   },
        //   loading: () => const LoadingShimmer(height: 300),
        //   error: (e, s) {
        //     debugPrint(e.toString());
        //     return Container(
        //       padding: const EdgeInsets.all(16),
        //       decoration: BoxDecoration(
        //         border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
        //         borderRadius: BorderRadius.circular(12),
        //       ),
        //       child: Text(
        //         "Could not load safety advice. Please proceed with caution. Error: $e",
        //         style: const TextStyle(color: Colors.red),
        //       ),
        //     );
        //   }
        // ),
        // const SizedBox(height: 16),
        /// Declare Emergency Button
        ConstrainedActionButton(
          child: CommonElevatedButton(
            label: context.l10n.declare_emergency_now,
            backgroundColor: uiState.isEmergencyLive ? Colors.grey : Colors.red,
            foregroundColor: Colors.white,
            borderRadius: 12,
            onPressed: () {
              if (uiState.isEmergencyLive) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      "An emergency is already live. Please resolve it or send an update from the History tab.",
                    ),
                    backgroundColor: Colors.orange,
                  ),
                );
                return;
              }
              context.pushTyped(NamedRoute.declare_emergency);
            },
          ),
        ),
      ],
    );
  }
}

// class _AdviceContent extends StatelessWidget {
//   final EmergencyAdvice advice;
//
//   const _AdviceContent({required this.advice});
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final outlineColor = theme.colorScheme.outline.withValues(alpha: 0.5);
//
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: theme.colorScheme.surface,
//         border: Border.all(color: outlineColor),
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             advice.title.toUpperCase(),
//             style: theme.textTheme.titleMedium?.copyWith(
//               fontWeight: FontWeight.bold,
//               color: Colors.red,
//               letterSpacing: 1.2,
//             ),
//           ),
//           const SizedBox(height: 12),
//           Text(
//             advice.description,
//             style: theme.textTheme.bodyMedium?.copyWith(
//               height: 1.4,
//             ),
//           ),
//           const SizedBox(height: 16),
//           ...advice.bullets.map((bullet) => Padding(
//                 padding: const EdgeInsets.only(bottom: 8.0),
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text("• ", style: TextStyle(fontWeight: FontWeight.bold)),
//                     Expanded(
//                       child: Text(
//                         bullet,
//                         style: theme.textTheme.bodyMedium,
//                       ),
//                     ),
//                   ],
//                 ),
//               )),
//           const SizedBox(height: 16),
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: theme.colorScheme.surface.withValues(alpha: 0.5),
//               border: Border.all(color: outlineColor),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: advice.checklist
//                   .map((item) => Padding(
//                         padding: const EdgeInsets.symmetric(vertical: 6.0),
//                         child: Row(
//                           children: [
//                             Icon(
//                               Icons.check_box_outline_blank,
//                               size: 18,
//                               color: theme.colorScheme.primary.withValues(alpha: 0.7),
//                             ),
//                             const SizedBox(width: 12),
//                             Expanded(
//                               child: Text(
//                                 item,
//                                 style: theme.textTheme.bodySmall?.copyWith(
//                                   fontSize: 13,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ))
//                   .toList(),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
