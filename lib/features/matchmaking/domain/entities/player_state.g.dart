// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PlayerState _$PlayerStateFromJson(Map<String, dynamic> json) => _PlayerState(
  displayName: json['displayName'] as String? ?? '',
  progress: (json['progress'] as num?)?.toDouble() ?? 0,
  currentIndex: (json['currentIndex'] as num?)?.toInt() ?? 0,
  errors: (json['errors'] as num?)?.toInt() ?? 0,
  wpm: (json['wpm'] as num?)?.toDouble() ?? 0,
  finished: json['finished'] as bool? ?? false,
  finishTimestamp: (json['finishTimestamp'] as num?)?.toInt() ?? 0,
  score: (json['score'] as num?)?.toInt() ?? 0,
  skips: (json['skips'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$PlayerStateToJson(_PlayerState instance) =>
    <String, dynamic>{
      'displayName': instance.displayName,
      'progress': instance.progress,
      'currentIndex': instance.currentIndex,
      'errors': instance.errors,
      'wpm': instance.wpm,
      'finished': instance.finished,
      'finishTimestamp': instance.finishTimestamp,
      'score': instance.score,
      'skips': instance.skips,
    };
