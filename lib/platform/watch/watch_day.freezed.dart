// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'watch_day.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WatchDay {

/// `2026-08-28`
 String get day; int get sets; int get repsPerSet;
/// Create a copy of WatchDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WatchDayCopyWith<WatchDay> get copyWith => _$WatchDayCopyWithImpl<WatchDay>(this as WatchDay, _$identity);

  /// Serializes this WatchDay to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WatchDay&&(identical(other.day, day) || other.day == day)&&(identical(other.sets, sets) || other.sets == sets)&&(identical(other.repsPerSet, repsPerSet) || other.repsPerSet == repsPerSet));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,day,sets,repsPerSet);

@override
String toString() {
  return 'WatchDay(day: $day, sets: $sets, repsPerSet: $repsPerSet)';
}


}

/// @nodoc
abstract mixin class $WatchDayCopyWith<$Res>  {
  factory $WatchDayCopyWith(WatchDay value, $Res Function(WatchDay) _then) = _$WatchDayCopyWithImpl;
@useResult
$Res call({
 String day, int sets, int repsPerSet
});




}
/// @nodoc
class _$WatchDayCopyWithImpl<$Res>
    implements $WatchDayCopyWith<$Res> {
  _$WatchDayCopyWithImpl(this._self, this._then);

  final WatchDay _self;
  final $Res Function(WatchDay) _then;

/// Create a copy of WatchDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? sets = null,Object? repsPerSet = null,}) {
  return _then(_self.copyWith(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as String,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as int,repsPerSet: null == repsPerSet ? _self.repsPerSet : repsPerSet // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [WatchDay].
extension WatchDayPatterns on WatchDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WatchDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WatchDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WatchDay value)  $default,){
final _that = this;
switch (_that) {
case _WatchDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WatchDay value)?  $default,){
final _that = this;
switch (_that) {
case _WatchDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String day,  int sets,  int repsPerSet)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WatchDay() when $default != null:
return $default(_that.day,_that.sets,_that.repsPerSet);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String day,  int sets,  int repsPerSet)  $default,) {final _that = this;
switch (_that) {
case _WatchDay():
return $default(_that.day,_that.sets,_that.repsPerSet);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String day,  int sets,  int repsPerSet)?  $default,) {final _that = this;
switch (_that) {
case _WatchDay() when $default != null:
return $default(_that.day,_that.sets,_that.repsPerSet);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WatchDay implements WatchDay {
  const _WatchDay({required this.day, required this.sets, required this.repsPerSet});
  factory _WatchDay.fromJson(Map<String, dynamic> json) => _$WatchDayFromJson(json);

/// `2026-08-28`
@override final  String day;
@override final  int sets;
@override final  int repsPerSet;

/// Create a copy of WatchDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WatchDayCopyWith<_WatchDay> get copyWith => __$WatchDayCopyWithImpl<_WatchDay>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WatchDayToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WatchDay&&(identical(other.day, day) || other.day == day)&&(identical(other.sets, sets) || other.sets == sets)&&(identical(other.repsPerSet, repsPerSet) || other.repsPerSet == repsPerSet));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,day,sets,repsPerSet);

@override
String toString() {
  return 'WatchDay(day: $day, sets: $sets, repsPerSet: $repsPerSet)';
}


}

/// @nodoc
abstract mixin class _$WatchDayCopyWith<$Res> implements $WatchDayCopyWith<$Res> {
  factory _$WatchDayCopyWith(_WatchDay value, $Res Function(_WatchDay) _then) = __$WatchDayCopyWithImpl;
@override @useResult
$Res call({
 String day, int sets, int repsPerSet
});




}
/// @nodoc
class __$WatchDayCopyWithImpl<$Res>
    implements _$WatchDayCopyWith<$Res> {
  __$WatchDayCopyWithImpl(this._self, this._then);

  final _WatchDay _self;
  final $Res Function(_WatchDay) _then;

/// Create a copy of WatchDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? sets = null,Object? repsPerSet = null,}) {
  return _then(_WatchDay(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as String,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as int,repsPerSet: null == repsPerSet ? _self.repsPerSet : repsPerSet // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
