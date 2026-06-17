import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/state/media_service.dart';
import 'package:peer_support_mlmv/state/supabase_client.dart';
import 'package:peer_support_mlmv/util/local_file_image.dart';
class EmergencyImageRenderer extends HookConsumerWidget {
  final MediaItem mediaItem;

  const EmergencyImageRenderer({super.key, required this.mediaItem});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (mediaItem.bytes != null) {
      return Image.memory(
        mediaItem.bytes!,
        fit: BoxFit.cover,
        semanticLabel: 'Attached image preview',
      );
    }

    if (mediaItem.path.isNotEmpty) {
      final isLocal = !kIsWeb &&
          (mediaItem.path.startsWith('/') || mediaItem.path.contains(':\\'));
      if (isLocal) {
        return buildLocalFileImage(
          mediaItem.path,
          fit: BoxFit.cover,
          semanticLabel: 'Attached file preview',
        );
      } else {
        final supabaseClientAsync = ref.watch(supabaseClientProvider);
        return supabaseClientAsync.when(
          data: (client) {
            return FutureBuilder<String>(
              future: client.storage.from('emergency_media').createSignedUrl(mediaItem.path, 3600),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(),
                  ),);
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return const Icon(Icons.broken_image);
                }
                return Image.network(
                  snapshot.data!,
                  fit: BoxFit.cover,
                  semanticLabel: 'Attached file preview',
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Icon(Icons.broken_image),
        );
      }
    }

    return const Icon(Icons.broken_image);
  }
}
