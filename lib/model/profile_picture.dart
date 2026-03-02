import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

sealed class ProfilePicture {
  ImageProvider<Object> getImage();
}

class NetworkProfilePicture implements ProfilePicture {
  final Uri url;

  const NetworkProfilePicture(this.url);

  @override
  ImageProvider<Object> getImage() => NetworkImage(
        url.toString(),
        // headers: {if (authToken != null) "Authorization": "Bearer $authToken"},
      );
}

class LocalProfilePicture implements ProfilePicture {
  final XFile file;

  const LocalProfilePicture(this.file);

  @override
  ImageProvider<Object> getImage() {
    if (kIsWeb) {
      return NetworkImage(file.path);
    } else {
      return FileImage(File(file.path));
    }
  }
}
