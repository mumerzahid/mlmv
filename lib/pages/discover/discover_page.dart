import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/state/misc.dart';
import 'package:peer_support_mlmv/state/user.dart';
import 'package:peer_support_mlmv/util/riverpod_ext.dart';
import 'package:peer_support_mlmv/pages/profile/profile_chip.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/pages/discover/discover_filters.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:peer_support_mlmv/widgets/AccessibilityConfigButton.dart';
import 'package:peer_support_mlmv/widgets/loading_logo.dart';
import 'package:peer_support_mlmv/widgets/max_content_width_container.dart';
import 'package:url_launcher/url_launcher_string.dart';

class DiscoverPage extends HookWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      primary: true,
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: AppTheme.pagePaddingScrollable,
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index == 0) return const _DiscoverPageHeader();
                if (index == 1) return const DiscoverFiltersWidget();
                // handle other cases if needed
                return null;
              },
              childCount:
                  2, // as there are two widgets: header and DiscoverFiltersWidget
            ),
          ),
        ),
        const SliverPadding(
          padding: AppTheme.pagePaddingScrollable,
          sliver: SupportersList(),
        ),
        const SliverPadding(
          padding: AppTheme.pagePaddingScrollable,
          sliver: SliverToBoxAdapter(
            child: LoadingLogo(),
          ),
        ),
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Align(
            alignment: Alignment.bottomLeft,
            child:
                Padding(padding: EdgeInsets.all(8), child: VersionInfoText()),
          ),
        ),
        // const SliverPadding(
        //     padding: AppTheme.pagePaddingScrollable,
        //     sliver: const SliverToBoxAdapter(
        //         child: )),
      ],
    );
  }
}

class VersionInfoText extends ConsumerWidget {
  const VersionInfoText({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var packageInfo = ref.watch(packageInfoProvider).value;

    if (packageInfo == null) return const SizedBox();

    return ExcludeSemantics(
      child: Text(
        packageInfo.version,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
        ),
      ),
    );
  }
}

class _DiscoverPageHeader extends StatelessWidget {
  const _DiscoverPageHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final logo = Tooltip(
      message: context.l10n.supporters_logo_tooltip,
      child: TextButton(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('My Life My Voice', style: theme.textTheme.labelLarge),
            const SizedBox(width: 8),
            SvgPicture.asset(
              theme.svgLogoAsset,
              width: 32,
            ),
          ],
        ),
        onPressed: () {
          launchUrlString("https://www.mylifemyvoice.org.nz");
        },
      ),
    );

    return Stack(
      children: [
        Align(
          alignment: Alignment.center,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              top: 64,
              bottom: 32 + 16,
            ),
            child: Text(
              context.l10n.supporters_page_title,
              style: context.titleStyle,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        const Align(
          alignment: Alignment.topLeft,
          child: AccessibilityConfigButton(),
        ),
        Align(
          alignment: Alignment.topRight,
          child: ExcludeSemantics(child: logo),
        ),
      ],
    );
  }
}

class SupportersList extends ConsumerWidget {
  const SupportersList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(filteredSupportersProvider).sliverWhen(
      (supporters) {
        debugPrint("SUPPORTERS BUILD()");

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 6,
              ), // Adding vertical padding here
              child: MaxWidthContent(
                SupporterItem(
                  user: supporters[index],
                ),
              ),
            ),
            childCount: supporters.length,
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
    );
  }
}
