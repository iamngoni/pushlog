// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'watch_today.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WatchToday _$WatchTodayFromJson(Map<String, dynamic> json) => _WatchToday(
  owner: json['owner'] as String,
  day: json['day'] as String,
  reps: (json['reps'] as num).toInt(),
  marks:
      (json['marks'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const <int>[],
  sets: (json['sets'] as num?)?.toInt() ?? 0,
  repsPerSet: (json['repsPerSet'] as num?)?.toInt() ?? 0,
  ahead:
      (json['ahead'] as List<dynamic>?)
          ?.map((e) => WatchDay.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <WatchDay>[],
  kept:
      (json['kept'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$WatchTodayToJson(_WatchToday instance) =>
    <String, dynamic>{
      'owner': instance.owner,
      'day': instance.day,
      'reps': instance.reps,
      'marks': instance.marks,
      'sets': instance.sets,
      'repsPerSet': instance.repsPerSet,
      'ahead': instance.ahead.map((e) => e.toJson()).toList(),
      'kept': instance.kept,
    };
