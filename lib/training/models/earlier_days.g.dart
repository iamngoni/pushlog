// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'earlier_days.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EarlierDays _$EarlierDaysFromJson(Map<String, dynamic> json) => _EarlierDays(
  until: DateTime.parse(json['until'] as String),
  weekdays: (json['weekdays'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
);

Map<String, dynamic> _$EarlierDaysToJson(_EarlierDays instance) =>
    <String, dynamic>{
      'until': instance.until.toIso8601String(),
      'weekdays': instance.weekdays,
    };
