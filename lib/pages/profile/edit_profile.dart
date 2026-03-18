// import 'dart:ffi';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/Tag.dart';
import 'package:peer_support_mlmv/pages/profile/pick_image.dart';
import 'package:peer_support_mlmv/routing/go_router.dart';
import 'package:peer_support_mlmv/util/UpdatingTextEditingControllerHook.dart';
import 'package:peer_support_mlmv/state/edit_user.dart';
import 'package:peer_support_mlmv/util/env.dart';
import 'package:peer_support_mlmv/util/riverpod_ext.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/AccessibilityConfigButton.dart';
import 'package:peer_support_mlmv/widgets/location/LocationSelectorButton.dart';
import 'package:peer_support_mlmv/pages/profile/profile_tags_categorised.dart';

import 'package:peer_support_mlmv/state/auth.dart';
import 'package:peer_support_mlmv/widgets/DefaultPadding.dart';
import 'package:peer_support_mlmv/widgets/max_content_width_container.dart';
import 'package:url_launcher/url_launcher.dart';

GlobalKey switchKey = GlobalKey();

extension EditProfileWidgetRef on WidgetRef {
  Future<void> logout() => read(UserAuthNotifierProvider.notifier).logout();
}

class EditProfile extends ConsumerWidget {
  const EditProfile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool alignStart = MediaQuery.sizeOf(context).width > 700;
    final isInDraftMode = ref.watch(draftHasChanges).value ?? false;

    return Stack(
      children: [
        // Position the ThemeToggleButton to the left end of the screen
        AnimatedContainer(
          padding: EdgeInsets.only(
            top: isInDraftMode ? 62.0 : 0.0,
          ), // Adjusting padding dynamically, need to figure out how to do this without hard-coding.
          duration: AppTheme.defaultAnimationDuration,
          curve: Curves.easeInOut,
          child: ListView(
            padding: AppTheme.pagePaddingScrollable,
            children: [
              const _EditProfileHeader(),
              ...[
                //make children have explicit nodes
                DefaultPadding(
                  Wrap(
                    direction: Axis.horizontal,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 32,
                    runSpacing: 32,
                    children: [
                      Text(
                        context.l10n.profile_name,
                        style: context.headlineStyle,
                      ),
                      Container(
                        constraints: const BoxConstraints.tightFor(width: 200),
                        child: const _NameTextField(),
                      ),
                    ],
                  ),
                ),
                const ProfilePhotoEditor(),
                DefaultPadding(
                  Wrap(
                    direction: Axis.horizontal,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 32,
                    runSpacing: 32,
                    children: [
                      Text(
                        context.l10n.profile_supporter,
                        style: context.headlineStyle,
                      ),
                      const _SupporterSwitch(),
                    ],
                  ),
                ),
                DefaultPadding(
                  Wrap(
                    spacing: 32,
                    runSpacing: 32,
                    direction: Axis.horizontal,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        context.l10n.profile_location,
                        style: context.headlineStyle,
                      ),
                      const _LocationEditor(),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 32,
                ),
                Text(
                  context.l10n.profile_about_me,
                  style: context.headlineStyle,
                ),
                const DefaultPadding(EditProfileBio()),
                const SizedBox(
                  height: 32,
                ),
                Text(
                  context.l10n.profile_tags,
                  style: context.headlineStyle,
                ),
                const SizedBox(
                  height: 16,
                ),
                Wrap(
                  alignment:
                      alignStart ? WrapAlignment.start : WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var category
                        in (TagCategory.values.toList()
                          ..sort((a, b) => a.compareTo(b))))
                      ContainerSemantics(
                        label: context.l10n.profile_tags_semantics,
                        child: EditProfileTags(
                          category: category,
                        ),
                      ),
                  ],
                ),
                const SizedBox(
                  height: 64,
                ),
                const Align(
                  alignment: Alignment.topLeft,
                  child: _AdminConsoleButton(),
                ),
                const SizedBox(
                  height: 16,
                ),
                const Align(
                  alignment: Alignment.topLeft,
                  child: _DeleteUserButton(),
                ),
                const SizedBox(
                  height: AppTheme.bottomSpacing,
                ),
              ].map(
                (e) => MaxWidthContent(
                  e,
                ),
              ),
            ],
          ),
        ),
        if (isInDraftMode)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: DraftModePopup(),
          ),
      ],
    );
  }
}

class _EditProfileHeader extends StatelessWidget {
  const _EditProfileHeader();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      explicitChildNodes: true,
      child: Stack(
        children: [
          const Align(
            alignment: Alignment.topLeft,
            child: AccessibilityConfigButton(),
          ),
          // Center the "Edit Profile" text in the middle of the screen
          Align(
            alignment: Alignment.center,
            child: MergeSemantics(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: 64,
                  bottom: 32,
                ),
                child: Text(
                  context.l10n.profile_page_title,
                  style: context.titleStyle,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),

          // Position the LogoutButton to the right end of the screen and center vertically
          const Align(
            alignment: Alignment.topRight,
            child: LogoutButton(),
          ),
        ],
      ),
    );
  }
}

class LogoutButton extends ConsumerWidget {
  const LogoutButton({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var logoutLabel = context.l10n.logout_label;
    return ButtonSemantics(
      label: logoutLabel,
      action: logoutLabel,
      onTap: ref.logout,
      child: ElevatedButton(
        onPressed: ref.logout,
        child: Text(logoutLabel, style: context.largeLabelStyle),
      ),
    );
  }
}

class DraftModePopup extends ConsumerStatefulWidget {
  final Duration duration;

  const DraftModePopup({
    this.duration = AppTheme.defaultAnimationDuration,
    super.key,
  });

  @override
  DraftModePopupState createState() => DraftModePopupState();
}

class DraftModePopupState extends ConsumerState<DraftModePopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  bool? _previousIsVisible;
  bool isApplied = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
        reverseCurve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _showConfirmationDialog(
    BuildContext context,
    String action,
    VoidCallback onConfirm,
  ) async {
    String actionLabel = action == context.l10n.apply
        ? context.l10n.apply_changes
        : context.l10n.discard_changes;
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(actionLabel),
          content: Text(
            context.l10n.confirmAction(action.toLowerCase()),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(context.l10n.cancel),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              child: Text(action),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        );
      },
    );

    if (isConfirmed == true) {
      onConfirm();
    }
  }

  Widget _buildConfirmationButton({
    required String label,
    required Color backgroundColor,
    required VoidCallback onConfirm,
    required IconData icon,
  }) {
    String actionLabel = label == context.l10n.apply
        ? context.l10n.apply_changes
        : context.l10n.discard_changes;

    return ButtonSemantics(
      label: label,
      action: actionLabel,
      onTap: () {
        _showConfirmationDialog(context, label, onConfirm);
      },
      child: ExcludeSemantics(
        child: ElevatedButton.icon(
          onPressed: () {
            _showConfirmationDialog(context, label, onConfirm);
          },
          style: AppTheme.coloredElevatedButton(backgroundColor),
          icon: Icon(icon),
          label: Text(
            label,
            style: context.largeLabelStyle,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isVisible = ref.watch(draftHasChanges).value ?? false;

    if (_previousIsVisible != isVisible) {
      if (isVisible) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
      _previousIsVisible = isVisible;
    }

    final theme = Theme.of(context);

    return SlideTransition(
      position: _offsetAnimation,
      child: Container(
        color: context.theme.canvasColor,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        width: double.infinity,
        child: Wrap(
          direction: Axis.horizontal,
          runSpacing: 10,
          spacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          runAlignment: WrapAlignment.center,
          alignment: WrapAlignment.center,
          children: [
            Text(
              isApplied
                  ? context.l10n.profile_saving
                  : context.l10n.profile_unsaved,
              style: context.largeLabelStyle,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildConfirmationButton(
                  label: context.l10n.apply,
                  backgroundColor: theme.colorScheme.secondary,
                  onConfirm: () async {
                    try {
                      setState(() {
                        isApplied = true;
                      });

                      await ref.read(userDraftProvider.notifier).apply();

                      if (context.mounted) {
                        await Future<void>.delayed(widget.duration);
                        setState(() {
                          isApplied = false;
                        });
                      }
                    } catch (e, stackTrace) {
                      debugPrint("Error in apply: $e");
                      debugPrint("StackTrace: $stackTrace");
                      if (context.mounted) {
                        setState(() {
                          isApplied = false;
                        });
                      }
                    }
                  },
                  icon: Icons.check,
                ),
                const SizedBox(
                  width: 10,
                ),
                _buildConfirmationButton(
                  label: context.l10n.discard,
                  backgroundColor: theme.colorScheme.error,
                  onConfirm: () {
                    ref.read(userDraftProvider.notifier).discard();
                    setState(() {
                      isApplied = false;
                    });
                  },
                  icon: Icons.close,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminConsoleButton extends ConsumerWidget {
  const _AdminConsoleButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(currentUserIsAdminProvider).value ?? false;

    final showButton = isAdmin;

    if (!showButton) {
      return const SizedBox.shrink();
    }

    return ElevatedButton.icon(
      onPressed: () {
        context.goNamed(NamedRoute.admin_console.name);
      },
      icon: const Icon(Icons.analytics_outlined),
      label: Text(
        'Admin Console',
        style: context.largeLabelStyle,
      ),
      style: ElevatedButton.styleFrom(
        elevation: 0,
        foregroundColor: context.theme.colorScheme.onSecondary,
        backgroundColor: context.theme.colorScheme.secondary,
        side: BorderSide(
          color: context.theme.colorScheme.outline,
          width: 1,
        ),
      ),
    );
  }
}

class _DeleteUserButton extends ConsumerWidget {
  const _DeleteUserButton();

  Future<void> _showConfirmationDialog(
    BuildContext context,
    Future<void> Function() onConfirm,
  ) async {
    final isConfirmed = await showDialog<bool>(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(context.l10n.profile_delete),
          content: Text(context.l10n.profile_delete_warning),
          actions: <Widget>[
            TextButton(
              child: Text(context.l10n.cancel),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            OutlinedButton(
              onPressed: () {
                () async {
                  await onConfirm();
                  Navigator.of(context).pop(true);
                }();
              },
              style: AppTheme.coloredOutlinedButton(AppTheme.darkRed),
              child: Text(context.l10n.delete),
            ),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        );
      },
    );

    if (isConfirmed == true) {
      onConfirm();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton.icon(
      onPressed: () {
        _showConfirmationDialog(context, () async {
          await ref.read(UserAuthNotifierProvider.notifier).delete();
        });
      },
      style: AppTheme.coloredElevatedButton(AppTheme.darkRed),
      icon: const Icon(Icons.delete_outline, color: Colors.white),
      label: Text(
        context.l10n.profile_delete,
        style: context.largeLabelStyle.copyWith(
          color: Colors.white,
        ),
      ),
    );
  }
}

class _NameTextField extends HookConsumerWidget {
  const _NameTextField();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    InputBorder? underlineBorderStyle = theme.inputDecorationTheme.border;

    final value =
        ref.watch(currentUserProvider.selectWhenData((data) => data?.name));

    final controller = useUpdatingTextEditingController(value ?? "");

    return TextField(
      controller: controller,
      onChanged: (value) =>
          ref.read(userDraftProvider.notifier).set_name(value),
      decoration: InputDecoration(
        labelText: context.l10n.profile_name,
        hintText: context.l10n.profile_name_hinttext,
        border: underlineBorderStyle,
        enabledBorder: underlineBorderStyle,
        focusedBorder: underlineBorderStyle,
      ),
    );
  }
}

void showToast(BuildContext context, String message) {
  final theme = Theme.of(context);

  FToast fToast = FToast();
  fToast.init(context);
  fToast.removeQueuedCustomToasts();

  var switchBox = switchKey.currentContext?.findRenderObject() as RenderBox?;
  var switchPosition = switchBox?.localToGlobal(Offset.zero);
  var switchHeight = switchBox?.size.height ?? 0;

  Widget toast = Container(
    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24.0),
      color: theme.colorScheme.surface,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.priority_high, color: theme.colorScheme.onSurface),
        const SizedBox(width: 12.0),
        Text(message, style: TextStyle(color: theme.colorScheme.onSurface)),
      ],
    ),
  );

  fToast.showToast(
    child: toast,
    positionedToastBuilder: (context, child, gravity) {
      return TweenAnimationBuilder(
        tween: Tween<Offset>(
          begin: Offset(0, switchHeight),
          end: Offset.zero,
        ),
        duration: const Duration(milliseconds: 180),
        builder: (context, Offset value, child) {
          return Positioned(
            top: (switchPosition?.dy ?? 0) + value.dy,
            left: (switchPosition?.dx ?? 0) + (switchBox?.size.width ?? 0),
            child: child!,
          );
        },
        child: child,
      );
    },
  );
}

class _SupporterSwitch extends HookConsumerWidget {
  const _SupporterSwitch();

  Future<void> _showPublicInfoWarning(
    BuildContext context,
    VoidCallback onConfirm,
  ) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            context.l10n.warning,
          ),
          content: Text(
            context.l10n.profile_supporter_warning,
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                context.l10n.cancel,
              ),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              child: Text(
                context.l10n.confirm,
              ),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        );
      },
    );

    if (isConfirmed == true) {
      onConfirm();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSupporter = ref.watch(
          currentUserProvider.selectWhenData((data) => data?.is_supporter),
        ) ??
        false;

    final isVerified = ref.watch(
          currentUserProvider.selectWhenData((data) => data?.is_verified),
        ) ??
        false;

    final userName = ref.watch(
      currentUserProvider.selectWhenData((data) => data?.name),
    );

    onToggle(bool selected) {
      if (selected) {
        if (userName == null || userName.isEmpty) {
          showToast(
            context,
            context.l10n.supporter_must_have_name,
          );
        } else {
          _showPublicInfoWarning(context, () {
            ref.read(userDraftProvider.notifier).set_is_supporter(selected);
          });
        }
      } else {
        ref.read(userDraftProvider.notifier).set_is_supporter(selected);
      }
    }

    if (!isVerified) {
      final Uri url =
          Uri.parse('https://www.mylifemyvoice.org.nz/peer-support-training');
      return ButtonSemantics(
        label: context.l10n.profile_supporter_verification_link,
        onTap: () {
          launchUrl(url);
        },
        child: ElevatedButton.icon(
          onPressed: () {
            launchUrl(url);
          },
          icon: const Icon(Icons.verified_user),
          label: Text(
            context.l10n.profile_supporter_verification_link,
            style: context.largeLabelStyle,
          ),
          style: ElevatedButton.styleFrom(
            elevation: 0,
            foregroundColor: context.theme.colorScheme.onSecondary,
            backgroundColor: context.theme.colorScheme.secondary,
            side: BorderSide(
              color: context.theme.colorScheme.outline,
              width: 1,
            ),
          ),
        ),
      );
    }
    return ButtonSemantics(
      label: context.l10n.profile_supporter_label,
      onTap: () {
        onToggle(!isSupporter);
      },
      child: Switch(key: switchKey, value: isSupporter, onChanged: onToggle),
    );
  }
}

class EditProfileBio extends HookConsumerWidget {
  const EditProfileBio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final value = ref.watch(
      currentUserProvider.selectWhenData((data) => data?.bio),
    );

    final controller = useUpdatingTextEditingController(value ?? "");

    OutlineInputBorder outlineBorderStyle = OutlineInputBorder(
      borderSide: BorderSide(
        color: theme.colorScheme.outline,
        style: BorderStyle.solid,
      ),
    );

    return TextField(
      maxLines: null,
      minLines: 3,
      onChanged: (value) => ref.read(userDraftProvider.notifier).set_bio(value),
      decoration: InputDecoration(
        labelText: context.l10n.profile_about_me,
        hintText: context.l10n.profile_bio_hinttext,
        border: outlineBorderStyle,
        enabledBorder: outlineBorderStyle,
        focusedBorder: outlineBorderStyle,
      ),
      controller: controller,
    );
  }
}

class _LocationEditor extends ConsumerWidget {
  const _LocationEditor();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(
      currentUserProvider.selectWhenData((data) => data?.location),
    );

    return LocationSelectorButton(
      currentLocation: location,
      onLocationChanged: (value) {
        ref.read(userDraftProvider.notifier).set_location(value);
      },
      label: context.l10n.profile_location_hinttext,
    );
  }
}

// implement editprofiletags here to call the separate file
