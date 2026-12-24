// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settled_week.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SettledWeek _$SettledWeekFromJson(Map<String, dynamic> json) => _SettledWeek(
  sets: (json['sets'] as num).toInt(),
  repsPerSet: (json['repsPerSet'] as num).toInt(),
  capacity: (json['capacity'] as num).toInt(),
);

Map<String, dynamic> _$SettledWeekToJson(_SettledWeek instance) =>
    <String, dynamic>{
      'sets': instance.sets,
      'repsPerSet': instance.repsPerSet,
      'capacity': instance.capacity,
    };
