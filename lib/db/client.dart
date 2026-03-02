import 'package:ferry/ferry.dart';
import 'package:ferry/typed_links.dart';
import 'package:flutter/foundation.dart';
import 'package:gql_http_link/gql_http_link.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ferry_hive_store/ferry_hive_store.dart';
import 'package:http/http.dart' as http;
import 'package:peer_support_mlmv/db/auth_header_link.dart';
import 'package:peer_support_mlmv/db/blocking_handler.dart';
import 'package:peer_support_mlmv/db/update_chat_handler.dart';
import 'package:peer_support_mlmv/util/env.dart';
import 'package:peer_support_mlmv/util/ferry_ext.dart';

Future<Store> build_ferry_store() async {
  await Hive.initFlutter();

  final box = await Hive.openBox<dynamic>("graphql");
  return HiveStore(box);
}

extension UpdateProxy on CacheProxy {
  void updateQuery<TData, TVars>(
    OperationRequest<TData, TVars> request,
    TData Function(TData? data) update,
  ) {
    final old = readQuery(request);

    writeQuery(
      request,
      update(old),
    );
  }
}

class LoggingClient extends http.BaseClient {
  final http.Client _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    debugPrint('➡️ ${request.method} ${request.url}');
    request.headers.forEach((k, v) => debugPrint('   $k: $v'));
    if (request is http.Request) {
      debugPrint('   body: ${request.body}');
    }
    return _inner.send(request);
  }
}

///Minimal API surface for ferry to make it clear what the options are
class GraphQlClient {
  late final Client _client;

  GraphQlClient({
    required Store store,
    Map<String, String>? authHeaders,
  }) {
    final httpLink = HttpLink(
      HASURA_URL,
      defaultHeaders: {
        'Content-Type': 'application/json',
      },
      httpClient: LoggingClient(),
    );

    final authHeaderLink = AddAuthHeaderLink(authHeaders);

    final cache = Cache(
      store: store,
      typePolicies: {
        "users_blocks": TypePolicy(
          keyFields: {
            "user_id": true,
            "blocked_user_id": true,
          },
        ),
      },
    );

    final client = Client(
      link: Link.from([authHeaderLink, httpLink]),
      updateCacheHandlers: {
        addChatHandlerKey: addChatHandler,
        deleteChatHandlerKey: deleteChatHandler,
        blockUserHandlerKey: blockUserHandler,
        unblockUserHandlerKey: unblockUserHandler,
      },
      cache: cache,
    );

    _client = client;
  }

  String storeToString() {
    return _client.cache.store.keys.toString();
  }

  void evict<TData>(TData data) {
                                    _client.cache.store.delete(_client.cache.identify(data)!);
  }

  // void writeQuery<TData, TVars>(
  //   OperationRequest<TData, TVars> request,
  //   TData data,
  // ) {
  //   _client.cache.writeQuery(request, data);
  // }

  // void writeFragment<TData, TVars>(
  //   FragmentRequest<TData, TVars> request,
  //   TData data,
  // ) {
  //   _client.cache.writeFragment(request, data);
  // }

  ///Create a stream of responses for a given request. Will automatically update with new data if applied from another place in the app
  Stream<TData> watch<TData, TVars>(
    OperationRequest<TData, TVars> request,
  ) async* {
    final stream = _client.request(request).distinct_data();

    yield* stream;

    // yield* StreamGroup.merge(
    //   [
    //     stream,
    //     _client.cache.watchQuery(request).whereNotNull(),
    //   ],
    // ).distinct();
  }

  ///Returns the first response and then closes the stream. Useful for one-off requests
  Future<TData> get<TData, TVars>(OperationRequest<TData, TVars> request) =>
      _client.request(request).distinct_first;
}
