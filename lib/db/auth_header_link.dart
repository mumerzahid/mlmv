import 'package:ferry/ferry.dart';
import 'package:gql_exec/gql_exec.dart' as gql_exec;

/// A [Link] which adds an authorization header to requests
class AddAuthHeaderLink extends Link {
  final Map<String, String>? authHeaders;

  AddAuthHeaderLink(this.authHeaders);

  @override
  Stream<gql_exec.Response> request(
    gql_exec.Request request, [
    NextLink? forward,
  ]) async* {
    assert(forward != null);
    // final authHeaders = await getAuthHeaders();

    if (authHeaders != null) {
      final newReq = gql_exec.Request(
        operation: request.operation,
        variables: request.variables,
        context: request.context.updateEntry<gql_exec.HttpLinkHeaders>(
          (headers) => gql_exec.HttpLinkHeaders(
            headers: {...?headers?.headers, ...authHeaders!},
          ),
        ),
      );
      yield* forward!(newReq);
    } else {
      yield* forward!(request);
    }
  }
}
