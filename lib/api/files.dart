import 'package:peer_support_mlmv/model/User.dart';
import 'package:peer_support_mlmv/model/auth.dart';
import 'package:peer_support_mlmv/model/profile_picture.dart';
import 'package:peer_support_mlmv/util/env.dart';
import 'package:http/http.dart' as http;

class FilesApi {
  static Future<Uri?> tryGetSignedUrl(
    UserId userId,
    String path,
    UserAuth? auth,
  ) async {
    final getUploadUrl = Uri.parse("$FILES_API_ORIGIN/$path?user_id=$userId");
    final authHeaders = auth?.authHeaders ?? {};

    final response = await http.get(getUploadUrl, headers: authHeaders);

    if (response.statusCode != 200) return null;

    final uploadUrlString = response.body;
    return Uri.parse(uploadUrlString);
  }

  static Future<Uri?> tryGetUploadUrl(UserAuth auth, UserId userId) =>
      tryGetSignedUrl(userId, 'getUploadUrl', auth);

  static Future<Uri?> tryGetDownloadUrl(UserId userId, UserAuth? auth) =>
      tryGetSignedUrl(userId, 'getObject', auth);

  static Future<Uri?> tryGetPublicUrl(UserId userId) async {
    final url = Uri.parse("$FILES_S3_ORIGIN/$userId.jpg");
    final resp = await http.get(url);

    if (resp.statusCode == 200) {
      return url;
    }
    return null;
  }

  static Future<NetworkProfilePicture?> getProfilePicture(
    UserId userId,
    UserAuth? auth,
  ) async {
    final publicUrl = await tryGetPublicUrl(userId);
    if (publicUrl != null) return NetworkProfilePicture(publicUrl);
    final url = await tryGetDownloadUrl(userId, auth);
    if (url == null) return null;
    return NetworkProfilePicture(url);
  }
}
