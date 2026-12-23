// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weight_week.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WeightWeek {

/// A Monday.
 DateTime get start; int get reps;/// Mean of the week's weigh-ins, or null when there were none.
 int? get grams;
/// Create a copy of WeightWeek
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeightWeekCopyWith<WeightWeek> get copyWith => _$WeightWeekCopyWithImpl<WeightWeek>(this as WeightWeek, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeightWeek&&(identical(other.start, start) || other.start == start)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.grams, grams) || other.grams == grams));
}


@override
int get hashCode => Object.hash(runtimeType,start,reps,grams);

@override
String toString() {
  return 'WeightWeek(start: $start, reps: $reps, grams: $grams)';
}


}

/// @nodoc
abstract mixin class $WeightWeekCopyWith<$Res>  {
  factory $WeightWeekCopyWith(WeightWeek value, $Res Function(WeightWeek) _then) = _$WeightWeekCopyWithImpl;
@useResult
$Res call({
 DateTime start, int reps, int? grams
});




}
/// @nodoc
class _$WeightWeekCopyWithImpl<$Res>
    implements $WeightWeekCopyWith<$Res> {
  _$WeightWeekCopyWithImpl(this._self, this._then);

  final WeightWeek _self;
  final $Res Function(WeightWeek) _then;

/// Create a copy of WeightWeek
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? start = null,Object? reps = null,Object? grams = freezed,}) {
  return _then(_self.copyWith(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,grams: freezed == grams ? _self.grams : grams // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [WeightWeek].
extension WeightWeekPatterns on WeightWeek {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeightWeek value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeightWeek() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeightWeek value)  $default,){
final _that = this;
switch (_that) {
case _WeightWeek():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeightWeek value)?  $default,){
final _that = this;
switch (_that) {
case _WeightWeek() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime start,  int reps,  int? grams)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeightWeek() when $default != null:
return $default(_that.start,_that.reps,_that.grams);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime start,  int reps,  int? grams)  $default,) {final _that = this;
switch (_that) {
case _WeightWeek():
return $default(_that.start,_that.reps,_that.grams);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime start,  int reps,  int? grams)?  $default,) {final _that = this;
switch (_that) {
case _WeightWeek() when $default != null:
return $default(_that.start,_that.reps,_that.grams);case _:
  return null;

}
}

}

/// @nodoc


class _WeightWeek extends WeightWeek {
  const _WeightWeek({required this.start, required this.reps, this.grams}): super._();
  

/// A Monday.
@override final  DateTime start;
@override final  int reps;
/// Mean of the week's weigh-ins, or null when there were none.
@override final  int? grams;

/// Create a copy of WeightWeek
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeightWeekCopyWith<_WeightWeek> get copyWith => __$WeightWeekCopyWithImpl<_WeightWeek>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeightWeek&&(identical(other.start, start) || other.start == start)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.grams, grams) || other.grams == grams));
}


@override
int get hashCode => Object.hash(runtimeType,start,reps,grams);

@override
String toString() {
  return 'WeightWeek(start: $start, reps: $reps, grams: $grams)';
}


}

/// @nodoc
abstract mixin class _$WeightWeekCopyWith<$Res> implements $WeightWeekCopyWith<$Res> {
  factory _$WeightWeekCopyWith(_WeightWeek value, $Res Function(_WeightWeek) _then) = __$WeightWeekCopyWithImpl;
@override @useResult
$Res call({
 DateTime start, int reps, int? grams
});




}
/// @nodoc
class __$WeightWeekCopyWithImpl<$Res>
    implements _$WeightWeekCopyWith<$Res> {
  __$WeightWeekCopyWithImpl(this._self, this._then);

  final _WeightWeek _self;
  final $Res Function(_WeightWeek) _then;

/// Create a copy of WeightWeek
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? start = null,Object? reps = null,Object? grams = freezed,}) {
  return _then(_WeightWeek(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,grams: freezed == grams ? _self.grams : grams // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
