// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_outlook.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DayOutlook {

 DateTime get day; DayStage get stage; DayLog get log; int get reps; TrainingPlan? get plan;/// What the plan asks for. Null when it asks for nothing.
 PlannedSession? get session; List<SetLane> get lanes;/// Reps done after every planned set was full.
 List<RepMark> get extras;
/// Create a copy of DayOutlook
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayOutlookCopyWith<DayOutlook> get copyWith => _$DayOutlookCopyWithImpl<DayOutlook>(this as DayOutlook, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayOutlook&&(identical(other.day, day) || other.day == day)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.log, log) || other.log == log)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.plan, plan) || other.plan == plan)&&(identical(other.session, session) || other.session == session)&&const DeepCollectionEquality().equals(other.lanes, lanes)&&const DeepCollectionEquality().equals(other.extras, extras));
}


@override
int get hashCode => Object.hash(runtimeType,day,stage,log,reps,plan,session,const DeepCollectionEquality().hash(lanes),const DeepCollectionEquality().hash(extras));

@override
String toString() {
  return 'DayOutlook(day: $day, stage: $stage, log: $log, reps: $reps, plan: $plan, session: $session, lanes: $lanes, extras: $extras)';
}


}

/// @nodoc
abstract mixin class $DayOutlookCopyWith<$Res>  {
  factory $DayOutlookCopyWith(DayOutlook value, $Res Function(DayOutlook) _then) = _$DayOutlookCopyWithImpl;
@useResult
$Res call({
 DateTime day, DayStage stage, DayLog log, int reps, TrainingPlan? plan, PlannedSession? session, List<SetLane> lanes, List<RepMark> extras
});


$DayLogCopyWith<$Res> get log;

}
/// @nodoc
class _$DayOutlookCopyWithImpl<$Res>
    implements $DayOutlookCopyWith<$Res> {
  _$DayOutlookCopyWithImpl(this._self, this._then);

  final DayOutlook _self;
  final $Res Function(DayOutlook) _then;

/// Create a copy of DayOutlook
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? stage = null,Object? log = null,Object? reps = null,Object? plan = freezed,Object? session = freezed,Object? lanes = null,Object? extras = null,}) {
  return _then(_self.copyWith(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as DayStage,log: null == log ? _self.log : log // ignore: cast_nullable_to_non_nullable
as DayLog,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,plan: freezed == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as TrainingPlan?,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as PlannedSession?,lanes: null == lanes ? _self.lanes : lanes // ignore: cast_nullable_to_non_nullable
as List<SetLane>,extras: null == extras ? _self.extras : extras // ignore: cast_nullable_to_non_nullable
as List<RepMark>,
  ));
}
/// Create a copy of DayOutlook
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DayLogCopyWith<$Res> get log {
  
  return $DayLogCopyWith<$Res>(_self.log, (value) {
    return _then(_self.copyWith(log: value));
  });
}
}


/// Adds pattern-matching-related methods to [DayOutlook].
extension DayOutlookPatterns on DayOutlook {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayOutlook value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayOutlook() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayOutlook value)  $default,){
final _that = this;
switch (_that) {
case _DayOutlook():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayOutlook value)?  $default,){
final _that = this;
switch (_that) {
case _DayOutlook() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime day,  DayStage stage,  DayLog log,  int reps,  TrainingPlan? plan,  PlannedSession? session,  List<SetLane> lanes,  List<RepMark> extras)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayOutlook() when $default != null:
return $default(_that.day,_that.stage,_that.log,_that.reps,_that.plan,_that.session,_that.lanes,_that.extras);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime day,  DayStage stage,  DayLog log,  int reps,  TrainingPlan? plan,  PlannedSession? session,  List<SetLane> lanes,  List<RepMark> extras)  $default,) {final _that = this;
switch (_that) {
case _DayOutlook():
return $default(_that.day,_that.stage,_that.log,_that.reps,_that.plan,_that.session,_that.lanes,_that.extras);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime day,  DayStage stage,  DayLog log,  int reps,  TrainingPlan? plan,  PlannedSession? session,  List<SetLane> lanes,  List<RepMark> extras)?  $default,) {final _that = this;
switch (_that) {
case _DayOutlook() when $default != null:
return $default(_that.day,_that.stage,_that.log,_that.reps,_that.plan,_that.session,_that.lanes,_that.extras);case _:
  return null;

}
}

}

/// @nodoc


class _DayOutlook extends DayOutlook {
  const _DayOutlook({required this.day, required this.stage, required this.log, required this.reps, this.plan, this.session, final  List<SetLane> lanes = const <SetLane>[], final  List<RepMark> extras = const <RepMark>[]}): _lanes = lanes,_extras = extras,super._();
  

@override final  DateTime day;
@override final  DayStage stage;
@override final  DayLog log;
@override final  int reps;
@override final  TrainingPlan? plan;
/// What the plan asks for. Null when it asks for nothing.
@override final  PlannedSession? session;
 final  List<SetLane> _lanes;
@override@JsonKey() List<SetLane> get lanes {
  if (_lanes is EqualUnmodifiableListView) return _lanes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lanes);
}

/// Reps done after every planned set was full.
 final  List<RepMark> _extras;
/// Reps done after every planned set was full.
@override@JsonKey() List<RepMark> get extras {
  if (_extras is EqualUnmodifiableListView) return _extras;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_extras);
}


/// Create a copy of DayOutlook
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayOutlookCopyWith<_DayOutlook> get copyWith => __$DayOutlookCopyWithImpl<_DayOutlook>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayOutlook&&(identical(other.day, day) || other.day == day)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.log, log) || other.log == log)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.plan, plan) || other.plan == plan)&&(identical(other.session, session) || other.session == session)&&const DeepCollectionEquality().equals(other._lanes, _lanes)&&const DeepCollectionEquality().equals(other._extras, _extras));
}


@override
int get hashCode => Object.hash(runtimeType,day,stage,log,reps,plan,session,const DeepCollectionEquality().hash(_lanes),const DeepCollectionEquality().hash(_extras));

@override
String toString() {
  return 'DayOutlook(day: $day, stage: $stage, log: $log, reps: $reps, plan: $plan, session: $session, lanes: $lanes, extras: $extras)';
}


}

/// @nodoc
abstract mixin class _$DayOutlookCopyWith<$Res> implements $DayOutlookCopyWith<$Res> {
  factory _$DayOutlookCopyWith(_DayOutlook value, $Res Function(_DayOutlook) _then) = __$DayOutlookCopyWithImpl;
@override @useResult
$Res call({
 DateTime day, DayStage stage, DayLog log, int reps, TrainingPlan? plan, PlannedSession? session, List<SetLane> lanes, List<RepMark> extras
});


@override $DayLogCopyWith<$Res> get log;

}
/// @nodoc
class __$DayOutlookCopyWithImpl<$Res>
    implements _$DayOutlookCopyWith<$Res> {
  __$DayOutlookCopyWithImpl(this._self, this._then);

  final _DayOutlook _self;
  final $Res Function(_DayOutlook) _then;

/// Create a copy of DayOutlook
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? stage = null,Object? log = null,Object? reps = null,Object? plan = freezed,Object? session = freezed,Object? lanes = null,Object? extras = null,}) {
  return _then(_DayOutlook(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as DayStage,log: null == log ? _self.log : log // ignore: cast_nullable_to_non_nullable
as DayLog,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,plan: freezed == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as TrainingPlan?,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as PlannedSession?,lanes: null == lanes ? _self._lanes : lanes // ignore: cast_nullable_to_non_nullable
as List<SetLane>,extras: null == extras ? _self._extras : extras // ignore: cast_nullable_to_non_nullable
as List<RepMark>,
  ));
}

/// Create a copy of DayOutlook
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DayLogCopyWith<$Res> get log {
  
  return $DayLogCopyWith<$Res>(_self.log, (value) {
    return _then(_self.copyWith(log: value));
  });
}
}

// dart format on
