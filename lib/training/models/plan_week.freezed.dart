// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plan_week.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlanWeek {

/// Counted from 1, the way people say it.
 int get number; int get sets; int get repsPerSet;/// Ends with a retest.
 bool get isTest; bool get isNow;/// Reps from one day of the week, up to what a session asks for: today
/// while it is a training day, and otherwise the fullest day. Empty for
/// a week nobody has trained in.
 List<RepMark> get done;/// Whether each planned session was done, in order. Empty for a week
/// that has not started.
 List<bool> get sessions;
/// Create a copy of PlanWeek
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanWeekCopyWith<PlanWeek> get copyWith => _$PlanWeekCopyWithImpl<PlanWeek>(this as PlanWeek, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanWeek&&(identical(other.number, number) || other.number == number)&&(identical(other.sets, sets) || other.sets == sets)&&(identical(other.repsPerSet, repsPerSet) || other.repsPerSet == repsPerSet)&&(identical(other.isTest, isTest) || other.isTest == isTest)&&(identical(other.isNow, isNow) || other.isNow == isNow)&&const DeepCollectionEquality().equals(other.done, done)&&const DeepCollectionEquality().equals(other.sessions, sessions));
}


@override
int get hashCode => Object.hash(runtimeType,number,sets,repsPerSet,isTest,isNow,const DeepCollectionEquality().hash(done),const DeepCollectionEquality().hash(sessions));

@override
String toString() {
  return 'PlanWeek(number: $number, sets: $sets, repsPerSet: $repsPerSet, isTest: $isTest, isNow: $isNow, done: $done, sessions: $sessions)';
}


}

/// @nodoc
abstract mixin class $PlanWeekCopyWith<$Res>  {
  factory $PlanWeekCopyWith(PlanWeek value, $Res Function(PlanWeek) _then) = _$PlanWeekCopyWithImpl;
@useResult
$Res call({
 int number, int sets, int repsPerSet, bool isTest, bool isNow, List<RepMark> done, List<bool> sessions
});




}
/// @nodoc
class _$PlanWeekCopyWithImpl<$Res>
    implements $PlanWeekCopyWith<$Res> {
  _$PlanWeekCopyWithImpl(this._self, this._then);

  final PlanWeek _self;
  final $Res Function(PlanWeek) _then;

/// Create a copy of PlanWeek
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? number = null,Object? sets = null,Object? repsPerSet = null,Object? isTest = null,Object? isNow = null,Object? done = null,Object? sessions = null,}) {
  return _then(_self.copyWith(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as int,repsPerSet: null == repsPerSet ? _self.repsPerSet : repsPerSet // ignore: cast_nullable_to_non_nullable
as int,isTest: null == isTest ? _self.isTest : isTest // ignore: cast_nullable_to_non_nullable
as bool,isNow: null == isNow ? _self.isNow : isNow // ignore: cast_nullable_to_non_nullable
as bool,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as List<RepMark>,sessions: null == sessions ? _self.sessions : sessions // ignore: cast_nullable_to_non_nullable
as List<bool>,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanWeek].
extension PlanWeekPatterns on PlanWeek {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanWeek value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanWeek() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanWeek value)  $default,){
final _that = this;
switch (_that) {
case _PlanWeek():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanWeek value)?  $default,){
final _that = this;
switch (_that) {
case _PlanWeek() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int number,  int sets,  int repsPerSet,  bool isTest,  bool isNow,  List<RepMark> done,  List<bool> sessions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanWeek() when $default != null:
return $default(_that.number,_that.sets,_that.repsPerSet,_that.isTest,_that.isNow,_that.done,_that.sessions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int number,  int sets,  int repsPerSet,  bool isTest,  bool isNow,  List<RepMark> done,  List<bool> sessions)  $default,) {final _that = this;
switch (_that) {
case _PlanWeek():
return $default(_that.number,_that.sets,_that.repsPerSet,_that.isTest,_that.isNow,_that.done,_that.sessions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int number,  int sets,  int repsPerSet,  bool isTest,  bool isNow,  List<RepMark> done,  List<bool> sessions)?  $default,) {final _that = this;
switch (_that) {
case _PlanWeek() when $default != null:
return $default(_that.number,_that.sets,_that.repsPerSet,_that.isTest,_that.isNow,_that.done,_that.sessions);case _:
  return null;

}
}

}

/// @nodoc


class _PlanWeek extends PlanWeek {
  const _PlanWeek({required this.number, required this.sets, required this.repsPerSet, required this.isTest, this.isNow = false, final  List<RepMark> done = const <RepMark>[], final  List<bool> sessions = const <bool>[]}): _done = done,_sessions = sessions,super._();
  

/// Counted from 1, the way people say it.
@override final  int number;
@override final  int sets;
@override final  int repsPerSet;
/// Ends with a retest.
@override final  bool isTest;
@override@JsonKey() final  bool isNow;
/// Reps from one day of the week, up to what a session asks for: today
/// while it is a training day, and otherwise the fullest day. Empty for
/// a week nobody has trained in.
 final  List<RepMark> _done;
/// Reps from one day of the week, up to what a session asks for: today
/// while it is a training day, and otherwise the fullest day. Empty for
/// a week nobody has trained in.
@override@JsonKey() List<RepMark> get done {
  if (_done is EqualUnmodifiableListView) return _done;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_done);
}

/// Whether each planned session was done, in order. Empty for a week
/// that has not started.
 final  List<bool> _sessions;
/// Whether each planned session was done, in order. Empty for a week
/// that has not started.
@override@JsonKey() List<bool> get sessions {
  if (_sessions is EqualUnmodifiableListView) return _sessions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sessions);
}


/// Create a copy of PlanWeek
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanWeekCopyWith<_PlanWeek> get copyWith => __$PlanWeekCopyWithImpl<_PlanWeek>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanWeek&&(identical(other.number, number) || other.number == number)&&(identical(other.sets, sets) || other.sets == sets)&&(identical(other.repsPerSet, repsPerSet) || other.repsPerSet == repsPerSet)&&(identical(other.isTest, isTest) || other.isTest == isTest)&&(identical(other.isNow, isNow) || other.isNow == isNow)&&const DeepCollectionEquality().equals(other._done, _done)&&const DeepCollectionEquality().equals(other._sessions, _sessions));
}


@override
int get hashCode => Object.hash(runtimeType,number,sets,repsPerSet,isTest,isNow,const DeepCollectionEquality().hash(_done),const DeepCollectionEquality().hash(_sessions));

@override
String toString() {
  return 'PlanWeek(number: $number, sets: $sets, repsPerSet: $repsPerSet, isTest: $isTest, isNow: $isNow, done: $done, sessions: $sessions)';
}


}

/// @nodoc
abstract mixin class _$PlanWeekCopyWith<$Res> implements $PlanWeekCopyWith<$Res> {
  factory _$PlanWeekCopyWith(_PlanWeek value, $Res Function(_PlanWeek) _then) = __$PlanWeekCopyWithImpl;
@override @useResult
$Res call({
 int number, int sets, int repsPerSet, bool isTest, bool isNow, List<RepMark> done, List<bool> sessions
});




}
/// @nodoc
class __$PlanWeekCopyWithImpl<$Res>
    implements _$PlanWeekCopyWith<$Res> {
  __$PlanWeekCopyWithImpl(this._self, this._then);

  final _PlanWeek _self;
  final $Res Function(_PlanWeek) _then;

/// Create a copy of PlanWeek
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? number = null,Object? sets = null,Object? repsPerSet = null,Object? isTest = null,Object? isNow = null,Object? done = null,Object? sessions = null,}) {
  return _then(_PlanWeek(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as int,repsPerSet: null == repsPerSet ? _self.repsPerSet : repsPerSet // ignore: cast_nullable_to_non_nullable
as int,isTest: null == isTest ? _self.isTest : isTest // ignore: cast_nullable_to_non_nullable
as bool,isNow: null == isNow ? _self.isNow : isNow // ignore: cast_nullable_to_non_nullable
as bool,done: null == done ? _self._done : done // ignore: cast_nullable_to_non_nullable
as List<RepMark>,sessions: null == sessions ? _self._sessions : sessions // ignore: cast_nullable_to_non_nullable
as List<bool>,
  ));
}


}

// dart format on
