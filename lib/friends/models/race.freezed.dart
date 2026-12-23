// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'race.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Race {

 LeaderboardPeriod get period;/// Everyone, you included, most reps first.
 List<FriendProfile> get runners; FriendProfile get me; FriendProfile? get rival;
/// Create a copy of Race
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RaceCopyWith<Race> get copyWith => _$RaceCopyWithImpl<Race>(this as Race, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Race&&(identical(other.period, period) || other.period == period)&&const DeepCollectionEquality().equals(other.runners, runners)&&(identical(other.me, me) || other.me == me)&&(identical(other.rival, rival) || other.rival == rival));
}


@override
int get hashCode => Object.hash(runtimeType,period,const DeepCollectionEquality().hash(runners),me,rival);

@override
String toString() {
  return 'Race(period: $period, runners: $runners, me: $me, rival: $rival)';
}


}

/// @nodoc
abstract mixin class $RaceCopyWith<$Res>  {
  factory $RaceCopyWith(Race value, $Res Function(Race) _then) = _$RaceCopyWithImpl;
@useResult
$Res call({
 LeaderboardPeriod period, List<FriendProfile> runners, FriendProfile me, FriendProfile? rival
});




}
/// @nodoc
class _$RaceCopyWithImpl<$Res>
    implements $RaceCopyWith<$Res> {
  _$RaceCopyWithImpl(this._self, this._then);

  final Race _self;
  final $Res Function(Race) _then;

/// Create a copy of Race
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? period = null,Object? runners = null,Object? me = null,Object? rival = freezed,}) {
  return _then(_self.copyWith(
period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as LeaderboardPeriod,runners: null == runners ? _self.runners : runners // ignore: cast_nullable_to_non_nullable
as List<FriendProfile>,me: null == me ? _self.me : me // ignore: cast_nullable_to_non_nullable
as FriendProfile,rival: freezed == rival ? _self.rival : rival // ignore: cast_nullable_to_non_nullable
as FriendProfile?,
  ));
}

}


/// Adds pattern-matching-related methods to [Race].
extension RacePatterns on Race {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Race value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Race() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Race value)  $default,){
final _that = this;
switch (_that) {
case _Race():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Race value)?  $default,){
final _that = this;
switch (_that) {
case _Race() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LeaderboardPeriod period,  List<FriendProfile> runners,  FriendProfile me,  FriendProfile? rival)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Race() when $default != null:
return $default(_that.period,_that.runners,_that.me,_that.rival);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LeaderboardPeriod period,  List<FriendProfile> runners,  FriendProfile me,  FriendProfile? rival)  $default,) {final _that = this;
switch (_that) {
case _Race():
return $default(_that.period,_that.runners,_that.me,_that.rival);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LeaderboardPeriod period,  List<FriendProfile> runners,  FriendProfile me,  FriendProfile? rival)?  $default,) {final _that = this;
switch (_that) {
case _Race() when $default != null:
return $default(_that.period,_that.runners,_that.me,_that.rival);case _:
  return null;

}
}

}

/// @nodoc


class _Race extends Race {
  const _Race({required this.period, required final  List<FriendProfile> runners, required this.me, this.rival}): _runners = runners,super._();
  

@override final  LeaderboardPeriod period;
/// Everyone, you included, most reps first.
 final  List<FriendProfile> _runners;
/// Everyone, you included, most reps first.
@override List<FriendProfile> get runners {
  if (_runners is EqualUnmodifiableListView) return _runners;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_runners);
}

@override final  FriendProfile me;
@override final  FriendProfile? rival;

/// Create a copy of Race
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RaceCopyWith<_Race> get copyWith => __$RaceCopyWithImpl<_Race>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Race&&(identical(other.period, period) || other.period == period)&&const DeepCollectionEquality().equals(other._runners, _runners)&&(identical(other.me, me) || other.me == me)&&(identical(other.rival, rival) || other.rival == rival));
}


@override
int get hashCode => Object.hash(runtimeType,period,const DeepCollectionEquality().hash(_runners),me,rival);

@override
String toString() {
  return 'Race(period: $period, runners: $runners, me: $me, rival: $rival)';
}


}

/// @nodoc
abstract mixin class _$RaceCopyWith<$Res> implements $RaceCopyWith<$Res> {
  factory _$RaceCopyWith(_Race value, $Res Function(_Race) _then) = __$RaceCopyWithImpl;
@override @useResult
$Res call({
 LeaderboardPeriod period, List<FriendProfile> runners, FriendProfile me, FriendProfile? rival
});




}
/// @nodoc
class __$RaceCopyWithImpl<$Res>
    implements _$RaceCopyWith<$Res> {
  __$RaceCopyWithImpl(this._self, this._then);

  final _Race _self;
  final $Res Function(_Race) _then;

/// Create a copy of Race
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? period = null,Object? runners = null,Object? me = null,Object? rival = freezed,}) {
  return _then(_Race(
period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as LeaderboardPeriod,runners: null == runners ? _self._runners : runners // ignore: cast_nullable_to_non_nullable
as List<FriendProfile>,me: null == me ? _self.me : me // ignore: cast_nullable_to_non_nullable
as FriendProfile,rival: freezed == rival ? _self.rival : rival // ignore: cast_nullable_to_non_nullable
as FriendProfile?,
  ));
}


}

// dart format on
