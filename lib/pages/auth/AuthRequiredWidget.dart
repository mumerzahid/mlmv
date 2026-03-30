import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/pages/auth/QuickAuthWidget.dart';
import 'package:peer_support_mlmv/util/riverpod_ext.dart';

import 'package:peer_support_mlmv/state/auth.dart';

class AuthRequiredWidget extends ConsumerWidget {
  const AuthRequiredWidget(this.buildChild,
      {super.key, this.action, this.requireAdmin = false,});

  final Widget Function(BuildContext context) buildChild;
  final String? action;
  final bool requireAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // For admin-only pages, check admin status first
    if (requireAdmin) {
      return ref.watch(currentUserIsAdminProvider).widgetWhen((isAdmin) {
        if (isAdmin) {
          return buildChild(context);
        } else {
          // User is either not authenticated or not an admin - show access denied
          return Scaffold(
            appBar: AppBar(title: const Text('Access Denied')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lock, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text(
                      'Admin Access Required',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'You do not have permission to access this page.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
      });
    }

    // For regular pages, just check authentication
    return ref.watch(currentUserIdProvider).widgetWhen((userId) {
      if (userId == null) {
        return QuickAuthWidget(
          action: action,
        );
      } else {
        return buildChild(context);
      }
    });
  }
}
