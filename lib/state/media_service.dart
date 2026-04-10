import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:video_player/video_player.dart';

enum MediaType { image, video, audio, file, unknown }

class MediaItem {
  final String id;
  final String path; // local path or temp reference
  final String? name;
  final MediaType type;
  final int? size;
  final Uint8List? bytes; // optional (web / preview)

  MediaItem({
    required this.id,
    required this.path,
    required this.type,
    this.name,
    this.size,
    this.bytes,
  });

  /// This is the value you send to backend later
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "path": path,
      "name": name,
      "type": type.name,
      "size": size,
    };
  }

  factory MediaItem.fromJson(Map<String, dynamic> json) {
    return MediaItem(
      id: json["id"] as String,
      path: json["path"] as String,
      name: json["name"] as String?,
      type: MediaType.values.firstWhere(
        (e) => e.name == json["type"],
        orElse: () => MediaType.unknown,
      ),
      size: json["size"] as int?,
    );
  }
}

class MediaService {
  final ImagePicker _imagePicker = ImagePicker();

  Future<MediaItem?> pickImage({required ImageSource source}) async {
    final file = await _imagePicker.pickImage(
      source: source,
      preferredCameraDevice: CameraDevice.front,
      imageQuality: 50, // compress to save space
      maxWidth: 1024,
      maxHeight: 1024,
    );

    if (file == null) return null;

    return MediaItem(
      id: const Uuid().v4(),
      path: file.path,
      name: file.name,
      type: MediaType.image,
    );
  }

  Future<MediaItem?> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      withData: true, 
    );

    if (result == null || result.files.isEmpty) return null;

    final file = result.files.first;

    return MediaItem(
      id: const Uuid().v4(),
      path: file.path ?? '',
      name: file.name,
      size: file.size,
      bytes: file.bytes,
      type: _detectType(file.extension),
    );
  }

  MediaType _detectType(String? ext) {
    if (ext == null) return MediaType.unknown;

    final e = ext.toLowerCase();

    if (['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(e)) {
      return MediaType.image;
    }
    if (['mp4', 'mov', 'avi'].contains(e)) {
      return MediaType.video;
    }
    if (['mp3', 'wav', 'aac'].contains(e)) {
      return MediaType.audio;
    }
    if (['pdf', 'doc', 'docx', 'txt'].contains(e)) {
      return MediaType.file;
    }

    return MediaType.unknown;
  }
}

final mediaServiceProvider = Provider<MediaService>((ref) {
  return MediaService();
});

class MediaRenderer extends StatelessWidget {
  final MediaItem media;

  const MediaRenderer({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
    switch (media.type) {
      case MediaType.image:
        return _buildImage();

      case MediaType.video:
        return _buildVideo();

      case MediaType.audio:
        return const Icon(Icons.audiotrack, size: 50);

      case MediaType.file:
        return ListTile(
          leading: const Icon(Icons.insert_drive_file),
          title: Text(media.name ?? "File"),
        );

      default:
        return const Icon(Icons.help_outline);
    }
  }

  Widget _buildImage() {
    if (media.bytes != null) {
      return Image.memory(
        media.bytes!,
        fit: BoxFit.cover,
        semanticLabel: 'Attached image preview',
      );
    }

    if (media.path.isNotEmpty) {
      return Image.file(
        File(media.path),
        semanticLabel: 'Attached file preview',
      );
    }

    return const Icon(Icons.broken_image);
  }

  Widget _buildVideo() {
    return _VideoPlayerWidget(path: media.path);
  }
}

class _VideoPlayerWidget extends StatefulWidget {
  final String path;

  const _VideoPlayerWidget({required this.path});

  @override
  State<_VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<_VideoPlayerWidget> {
  late VideoPlayerController controller;

  @override
  void initState() {
    super.initState();
    controller = VideoPlayerController.file(File(widget.path))
      ..initialize().then((_) {
        setState(() {});
        controller.play();
      });
  }

  @override
  Widget build(BuildContext context) {
    if (!controller.value.isInitialized) {
      return const CircularProgressIndicator();
    }

    return AspectRatio(
      aspectRatio: controller.value.aspectRatio,
      child: VideoPlayer(controller),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
