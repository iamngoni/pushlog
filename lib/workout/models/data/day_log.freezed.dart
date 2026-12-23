// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_log.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DayLog {

 DateTime get date; List<WorkoutSession> get sessions;
/// Create a copy of DayLog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayLogCopyWith<DayLog> get copyWith => _$DayLogCopyWithImpl<DayLog>(this as DayLog, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayLog&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.sessions, sessions));
}


@override
int get hashCode => Object.hash(runtimeType,date,const DeepCollectionEquality().hash(sessions));

@override
String toString() {
  return 'DayLog(date: $date, sessions: $sessions)';
}


}

/// @nodoc
abstract mixin class $DayLogCopyWith<$Res>  {
  factory $DayLogCopyWith(DayLog value, $Res Function(DayLog) _then) = _$DayLogCopyWithImpl;
@useResult
$Res call({
 DateTime date, List<WorkoutSession> sessions
});




}
/// @nodoc
class _$DayLogCopyWithImpl<$Res>
    implements $DayLogCopyWith<$Res> {
  _$DayLogCopyWithImpl(this._self, this._then);

  final DayLog _self;
  final $Res Function(DayLog) _then;

/// Create a copy of DayLog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? sessions = null,}) {
  return _then(_self.copyWith(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,sessions: null == sessions ? _self.sessions : sessions // ignore: cast_nullable_to_non_nullable
as List<WorkoutSession>,
  ));
}

}


/// Adds pattern-matching-related methods to [DayLog].
extension DayLogPatterns on DayLog {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayLog value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayLog() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayLog value)  $default,){
final _that = this;
switch (_that) {
case _DayLog():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayLog value)?  $default,){
final _that = this;
switch (_that) {
case _DayLog() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  List<WorkoutSession> sessions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayLog() when $default != null:
return $default(_that.date,_that.sessions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  List<WorkoutSession> sessions)  $default,) {final _that = this;
switch (_that) {
case _DayLog():
return $default(_that.date,_that.sessions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  List<WorkoutSession> sessions)?  $default,) {final _that = this;
switch (_that) {
case _DayLog() when $default != null:
return $default(_that.date,_that.sessions);case _:
  return null;

}
}

}

/// @nodoc


class _DayLog extends DayLog {
  const _DayLog({required this.date, final  List<WorkoutSession> sessions = const <WorkoutSession>[]}): _sessions = sessions,super._();
  

@override final  DateTime date;
 final  List<WorkoutSession> _sessions;
@override@JsonKey() List<WorkoutSession> get sessions {
  if (_sessions is EqualUnmodifiableListView) return _sessions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sessions);
}


/// Create a copy of DayLog
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayLogCopyWith<_DayLog> get copyWith => __$DayLogCopyWithImpl<_DayLog>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayLog&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other._sessions, _sessions));
}


@override
int get hashCode => Object.hash(runtimeType,date,const DeepCollectionEquality().hash(_sessions));

@override
String toString() {
  return 'DayLog(date: $date, sessions: $sessions)';
}


}

/// @nodoc
abstract mixin class _$DayLogCopyWith<$Res> implements $DayLogCopyWith<$Res> {
  factory _$DayLogCopyWith(_DayLog value, $Res Function(_DayLog) _then) = __$DayLogCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, List<WorkoutSession> sessions
});




}
/// @nodoc
class __$DayLogCopyWithImpl<$Res>
    implements _$DayLogCopyWith<$Res> {
  __$DayLogCopyWithImpl(this._self, this._then);

  final _DayLog _self;
  final $Res Function(_DayLog) _then;

/// Create a copy of DayLog
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? sessions = null,}) {
  return _then(_DayLog(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,sessions: null == sessions ? _self._sessions : sessions // ignore: cast_nullable_to_non_nullable
as List<WorkoutSession>,
  ));
}


}

// dart format on
