import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_chat_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_dashboard_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/tabs/emergency_page.dart';
import 'package:peer_support_mlmv/pages/emergency/emergency_theme_change_widget.dart';
import 'package:peer_support_mlmv/pages/emergency/tabs/history_page.dart';
import 'package:peer_support_mlmv/pages/emergency/tabs/plan_page.dart';
import 'package:peer_support_mlmv/pages/emergency/tabs/info_hub_page.dart';
import 'package:peer_support_mlmv/pages/emergency/text_scaler_widget.dart';
import 'package:peer_support_mlmv/state/emergencyFontScale.dart';
import 'package:peer_support_mlmv/state/fontSizeMode.dart';

import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/util/images.dart';

class EmergencyModuleDashboard extends HookConsumerWidget {
  const EmergencyModuleDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final initialTabIndex = ref.read(emergencyTabIndexProvider);
    final tabController = useTabController(
      initialLength: 4,
      initialIndex: initialTabIndex,
    );
    useListenable(tabController);

    // Sync provider -> TabController
    ref.listen(emergencyTabIndexProvider, (previous, next) {
      if (tabController.index != next) {
        tabController.animateTo(next);
      }
    });

    // Sync TabController -> provider
    useEffect(() {
      void listener() {
        if (!tabController.indexIsChanging) {
          ref.read(emergencyTabIndexProvider.notifier).state =
              tabController.index;
        }
      }

      tabController.addListener(listener);
      return () => tabController.removeListener(listener);
    }, [tabController],);

    ref.listen(emergencyTabIndexProvider, (previous, next) {
      if (next != 2) return;
      ref
          .read(emergencyPlanStateProvider.notifier)
          .refreshLiveSessionForHistoryTab();
      ref.invalidate(supporterLiveEmergencySessionProvider);
      ref.invalidate(supporterEmergencyChatSessionProvider);
    });

    final scalePoints = ref.watch(emergencyFontScaleProvider);
    final fontSizeSetting =
        ref.watch(fontSizeProvider).value ?? FontSizeSetting.system;

    final baseScale = switch (fontSizeSetting) {
      FontSizeSetting.large => 1.4,
      _ => 1.0,
    };

    final textScaler = TextScaler.linear(baseScale + (scalePoints * 0.1));

    Color getActiveColor(int index) {
      return switch (index) {
        0 => AppTheme.emergencyPlanColor, // Plan
        1 => AppTheme.emergencyEmergencyColor, // Emergency
        2 => AppTheme.emergencyHistoryColor, // History
        3 => Colors.blueGrey, // Resources
        _ => theme.colorScheme.primary,
      };
    }

    final activeColor = getActiveColor(tabController.index);
    final isEmergencyLive = ref.watch(
      emergencyPlanStateProvider.select((state) => state.isEmergencyLive),
    );
    // LEGACY (login invite flow): invite-only users saw History/live chat only.
    // final isEmergencyContactOnly =
    //     ref.watch(hasEmergencyContactOnlyAccessProvider).valueOrNull ?? false;
    // if (isEmergencyContactOnly) { return Column(... HistoryPage only ...); }

    final supporterLiveSession =
        ref.watch(supporterLiveEmergencySessionProvider).valueOrNull;

    Widget buildTab({required int index, required String assetPath, required String label,}) {
      final isSelected = tabController.index == index;
      final color = isSelected
          ? getActiveColor(index)
          : theme.colorScheme.onSurfaceVariant;

      Widget icon = SvgPicture.asset(
        assetPath,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        width: 22,
        height: 22,
      );

      if (index == 2 && (isEmergencyLive || supporterLiveSession != null)) {
        icon = Badge(
          backgroundColor: Colors.red,
          smallSize: 10,
          child: icon,
        );
      }

      return Tab(
        icon: index == 3 
            ? Icon(Icons.info_outline, color: color, size: 22)
            : icon,
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      );
    }

    return Column(
      children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Text(
                //   context.l10n.safety_link,
                //   style: const TextStyle(
                //     fontWeight: FontWeight.w700,
                //     color: AppTheme.emergencyPlanColor,
                //   ),
                // ),
                const TextScalerWidget(),
                const EmergencyThemeChangeWidget(),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(context.l10n.emergency_tab_emergency),
                ),
              ],
            ),
          ),
          TabBar(
            controller: tabController,
            indicatorColor: activeColor,
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: [
              buildTab(
                index: 0,
                assetPath: AppImages.planImage,
                label: context.l10n.emergency_tab_plan,
              ),
              buildTab(
                index: 1,
                assetPath: AppImages.emergencyImage,
                label: context.l10n.emergency_tab_emergency,
              ),
              buildTab(
                index: 2,
                assetPath: AppImages.historyImage,
                label: context.l10n.emergency_tab_history,
              ),
              buildTab(
                index: 3,
                assetPath: '', // Not used for index 3
                label: context.l10n.emergency_tab_info_hub,
              ),
            ],
          ),
          Expanded(
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: textScaler),
              child: TabBarView(
                controller: tabController,
                // On web, horizontal swipe competes with taps inside tab content.
                physics: kIsWeb
                    ? const NeverScrollableScrollPhysics()
                    : const ClampingScrollPhysics(),
                children: const [
                  PlanPage(),
                  EmergencyPage(),
                  HistoryPage(),
                  InfoHubPage(),
                ],
              ),
            ),
          ),
        ],
    );
  }
}
