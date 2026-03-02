import 'package:flutter/foundation.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/db/client.dart';

final _storeProvider = FutureProvider((ref) => build_ferry_store());

final ferryClientProvider = FutureProvider(
  (ref) async {
    final store = await ref.watch(_storeProvider.future);

    final userAuth = await ref.watch(UserAuthNotifierProvider.future);

    ref.read(UserAuthNotifierProvider.notifier).readOrInvalidateIfExpired();

    ref.listen(UserAuthNotifierProvider.future,
        (prevUserAuthF, newAuthF) async {
      final prevUserAuth = await prevUserAuthF;
      final newAuth = await newAuthF;

      if (newAuth == null && prevUserAuth != null) {
        const keyPrefix = "supporter_chats";

        debugPrint("KEYS:");
        final List<String> keysToDelete = [];
        for (final key in store.keys) {
          if (key.startsWith(keyPrefix)) {
            keysToDelete.add(key);
          }
          // debugPrint(key);
        }

        debugPrint("DELETING KEYS: $keysToDelete");

        store.deleteAll(keysToDelete);
      }
    });

    final client =
        GraphQlClient(store: store, authHeaders: userAuth?.authHeaders);

    return client;
  },
);
