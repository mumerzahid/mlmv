import 'package:peer_support_mlmv/model/auth.dart';
import 'package:peer_support_mlmv/util/env.dart';
import 'package:http/http.dart' as http;

final deleteUserUrl = Uri.parse("$ACCOUNT_MGMT_API_ORIGIN/deleteUser");

class AccountApi {
  static Future<void> deleteUser(UserAuth userAuth) async {
    final response =
        await http.get(deleteUserUrl, headers: userAuth.authHeaders);

    if (response.statusCode != 200) {
      throw Exception("Failed to delete user:  ${response.toString()}");
    }
  }
}
