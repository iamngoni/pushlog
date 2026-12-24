// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'watch_day.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WatchDay _$WatchDayFromJson(Map<String, dynamic> json) => _WatchDay(
  day: json['day'] as String,
  sets: (json['sets'] as num).toInt(),
  repsPerSet: (json['repsPerSet'] as num).toInt(),
);

Map<String, dynamic> _$WatchDayToJson(_WatchDay instance) => <String, dynamic>{
  'day': instance.day,
  'sets': instance.sets,
  'repsPerSet': instance.repsPerSet,
};
