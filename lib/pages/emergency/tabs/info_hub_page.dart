import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/info_hub_sections/news/news_view.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/info_hub_sections/resources/resource_view.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class InfoHubPage extends StatefulWidget {
  const InfoHubPage({super.key});

  @override
  State<InfoHubPage> createState() => _InfoHubPageState();
}

class _InfoHubPageState extends State<InfoHubPage> with SingleTickerProviderStateMixin {
  late TabController _subTabController;

  @override
  void initState() {
    super.initState();
    _subTabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _subTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Sub-Tab Bar Container
        Container(
          color: theme.colorScheme.surface,
          child: TabBar(
            controller: _subTabController,
            labelColor: theme.colorScheme.primary,
            unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
            indicatorColor: theme.colorScheme.primary,
            indicatorWeight: 2,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
            tabs: [
              Tab(
                height: 56,
                child: Semantics(
                  label: 'Switch to Safety News sub-tab',
                  child: Text(context.l10n.emergency_sub_tab_news, style: TextStyle(
                    fontSize: 12,
                  ),),
                ),
              ),
              Tab(
                height: 56,
                child: Semantics(
                  label: 'Switch to Trusted Links sub-tab',
                  child: Text(context.l10n.emergency_sub_tab_resources, style: TextStyle(
                    fontSize: 12,
                  ),),
                ),
              ),
            ],
          ),
        ),
        
        // Content Area
        Expanded(
          child: TabBarView(
            controller: _subTabController,
            physics: kIsWeb
                ? const NeverScrollableScrollPhysics()
                : const ClampingScrollPhysics(),
            children: const [
              NewsView(),
              ResourceView(),
            ],
          ),
        ),
      ],
    );
  }
}
