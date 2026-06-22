import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

Future<bool> uploadLocalEmergencyFile(
  StorageFileApi storage,
  String storagePath,
  String localPath,
) async {
  final file = File(localPath);
  if (!await file.exists()) {
    return false;
  }

  await storage.upload(
    storagePath,
    file,
    fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
  );
  return true;
}
