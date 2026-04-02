import 'package:freezed_annotation/freezed_annotation.dart';

part 'history_log_entry.freezed.dart';
part 'history_log_entry.g.dart';

@freezed
class HistoryLogEntry with _$HistoryLogEntry {
  const factory HistoryLogEntry({
    required String type, // Incident type, e.g., "House Fire"
    required DateTime timestamp,
    @Default(false) bool isMarkedSafe,
  }) = _HistoryLogEntry;

  factory HistoryLogEntry.fromJson(Map<String, dynamic> json) =>
      _$HistoryLogEntryFromJson(json);
}
