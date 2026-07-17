// ignore_for_file: always_use_package_imports

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/util/theme.dart';

import 'package:peer_support_mlmv/state/auth.dart';
import 'package:peer_support_mlmv/widgets/big_back_button.dart';

const loginButtonKey = Key('loginButton');

void showQuickAuthDialogOrElse(
  BuildContext context,
  WidgetRef ref,
  void Function() orElse, {
  required String action,
}) {
  final userId = ref.read(currentUserIdProvider);
  final user = userId.value;

  if (user == null) {
    showDialog<void>(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return Scaffold(
          body: QuickAuthWidget(
            action: action,
            closeOnSuccess: true,
          ),
        );
      },
    );
  } else {
    orElse();
  }
}

class QuickAuthWidget extends ConsumerWidget {
  const QuickAuthWidget({
    super.key,
    this.action,
    this.closeOnSuccess = false,
  });

  final String? action;
  final bool closeOnSuccess;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(UserAuthNotifierProvider, (previous, next) {
      next.whenData((userAuth) {
        if (userAuth != null && closeOnSuccess && context.mounted) {
          Navigator.of(context).pop();
        }
      });
    });

    final localizations = context.l10n;

    return Column(
      children: [
        const Align(alignment: Alignment.topLeft, child: BigBackButton()),
        Expanded(
          child: Center(
            child: Padding(
              padding: AppTheme.pagePadding,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    localizations.sign_up_or_login_message(
                      action ?? localizations.continue_phrase,
                    ),
                    style: context.headlineStyle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton(
                        key: loginButtonKey,
                        onPressed: () => ref
                            .read(UserAuthNotifierProvider.notifier)
                            .signup(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 4,
                            horizontal: 8,
                          ),
                          child: Text(
                            context.l10n.sign_up,
                            style: context.largeLabelStyle.copyWith(
                              color: context.theme.colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: 16,
                      ),
                      ElevatedButton(
                        onPressed: () async => (await ref
                            .read(UserAuthNotifierProvider.notifier)
                            .login()),
                        style: context.lightElevatedButtonStyle,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 4,
                            horizontal: 8,
                          ),
                          child: Text(
                            context.l10n.login,
                            style: context.largeLabelStyle,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 32,
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: Text(
                      context.l10n.sign_up_warning,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
