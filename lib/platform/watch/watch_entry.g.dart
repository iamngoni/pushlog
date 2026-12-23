// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'watch_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WatchEntry _$WatchEntryFromJson(Map<String, dynamic> json) => _WatchEntry(
  id: json['id'] as String,
  reps: (json['reps'] as num).toInt(),
  at: (json['at'] as num).toInt(),
  owner: json['owner'] as String?,
);

Map<String, dynamic> _$WatchEntryToJson(_WatchEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'reps': instance.reps,
      'at': instance.at,
      'owner': ?instance.owner,
    };
