import 'package:freezed_annotation/freezed_annotation.dart';

part 'emergency_advice.freezed.dart';
part 'emergency_advice.g.dart';

@freezed
class EmergencyAdvice with _$EmergencyAdvice {
  const factory EmergencyAdvice({
    @Default('CRITICAL ACTIONS') String title,
    @Default('') String description,
    @Default([]) List<String> bullets,
    @Default([]) List<String> checklist,
  }) = _EmergencyAdvice;

  factory EmergencyAdvice.fromJson(Map<String, dynamic> json) =>
      _$EmergencyAdviceFromJson(json);
}
