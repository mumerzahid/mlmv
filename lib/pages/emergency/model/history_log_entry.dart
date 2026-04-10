import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:peer_support_mlmv/state/media_service.dart';

part 'history_log_entry.freezed.dart';
part 'history_log_entry.g.dart';

class MediaItemConverter implements JsonConverter<MediaItem?, Map<String, dynamic>?> {
  const MediaItemConverter();

  @override
  MediaItem? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    return MediaItem.fromJson(json);
  }

  @override
  Map<String, dynamic>? toJson(MediaItem? object) {
    if (object == null) return null;
    return object.toJson();
  }
}

@freezed
class HistoryLogEntry with _$HistoryLogEntry {
  const factory HistoryLogEntry({
    required String type, // Incident type, e.g., "House Fire"
    required DateTime timestamp,
    @Default(false) bool isMarkedSafe,
    String? updateMessage,
    @MediaItemConverter() MediaItem? updateImage,
  }) = _HistoryLogEntry;

  factory HistoryLogEntry.fromJson(Map<String, dynamic> json) =>
      _$HistoryLogEntryFromJson(json);
}
