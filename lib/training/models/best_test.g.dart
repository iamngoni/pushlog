// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'best_test.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BestTest _$BestTestFromJson(Map<String, dynamic> json) => _BestTest(
  date: DateTime.parse(json['date'] as String),
  reps: (json['reps'] as num).toInt(),
);

Map<String, dynamic> _$BestTestToJson(_BestTest instance) => <String, dynamic>{
  'date': instance.date.toIso8601String(),
  'reps': instance.reps,
};
