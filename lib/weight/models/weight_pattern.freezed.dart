// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weight_pattern.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WeightPattern {

/// Weeks with both reps and a weigh-in. The rest say nothing.
 int get weeks;/// Pearson's r, from -1 to 1. Null until there are [fewestWeeks], or
/// when either side never changed.
 double? get coefficient;
/// Create a copy of WeightPattern
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeightPatternCopyWith<WeightPattern> get copyWith => _$WeightPatternCopyWithImpl<WeightPattern>(this as WeightPattern, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeightPattern&&(identical(other.weeks, weeks) || other.weeks == weeks)&&(identical(other.coefficient, coefficient) || other.coefficient == coefficient));
}


@override
int get hashCode => Object.hash(runtimeType,weeks,coefficient);

@override
String toString() {
  return 'WeightPattern(weeks: $weeks, coefficient: $coefficient)';
}


}

/// @nodoc
abstract mixin class $WeightPatternCopyWith<$Res>  {
  factory $WeightPatternCopyWith(WeightPattern value, $Res Function(WeightPattern) _then) = _$WeightPatternCopyWithImpl;
@useResult
$Res call({
 int weeks, double? coefficient
});




}
/// @nodoc
class _$WeightPatternCopyWithImpl<$Res>
    implements $WeightPatternCopyWith<$Res> {
  _$WeightPatternCopyWithImpl(this._self, this._then);

  final WeightPattern _self;
  final $Res Function(WeightPattern) _then;

/// Create a copy of WeightPattern
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? weeks = null,Object? coefficient = freezed,}) {
  return _then(_self.copyWith(
weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as int,coefficient: freezed == coefficient ? _self.coefficient : coefficient // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [WeightPattern].
extension WeightPatternPatterns on WeightPattern {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeightPattern value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeightPattern() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeightPattern value)  $default,){
final _that = this;
switch (_that) {
case _WeightPattern():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeightPattern value)?  $default,){
final _that = this;
switch (_that) {
case _WeightPattern() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int weeks,  double? coefficient)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeightPattern() when $default != null:
return $default(_that.weeks,_that.coefficient);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int weeks,  double? coefficient)  $default,) {final _that = this;
switch (_that) {
case _WeightPattern():
return $default(_that.weeks,_that.coefficient);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int weeks,  double? coefficient)?  $default,) {final _that = this;
switch (_that) {
case _WeightPattern() when $default != null:
return $default(_that.weeks,_that.coefficient);case _:
  return null;

}
}

}

/// @nodoc


class _WeightPattern extends WeightPattern {
  const _WeightPattern({required this.weeks, this.coefficient}): super._();
  

/// Weeks with both reps and a weigh-in. The rest say nothing.
@override final  int weeks;
/// Pearson's r, from -1 to 1. Null until there are [fewestWeeks], or
/// when either side never changed.
@override final  double? coefficient;

/// Create a copy of WeightPattern
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeightPatternCopyWith<_WeightPattern> get copyWith => __$WeightPatternCopyWithImpl<_WeightPattern>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeightPattern&&(identical(other.weeks, weeks) || other.weeks == weeks)&&(identical(other.coefficient, coefficient) || other.coefficient == coefficient));
}


@override
int get hashCode => Object.hash(runtimeType,weeks,coefficient);

@override
String toString() {
  return 'WeightPattern(weeks: $weeks, coefficient: $coefficient)';
}


}

/// @nodoc
abstract mixin class _$WeightPatternCopyWith<$Res> implements $WeightPatternCopyWith<$Res> {
  factory _$WeightPatternCopyWith(_WeightPattern value, $Res Function(_WeightPattern) _then) = __$WeightPatternCopyWithImpl;
@override @useResult
$Res call({
 int weeks, double? coefficient
});




}
/// @nodoc
class __$WeightPatternCopyWithImpl<$Res>
    implements _$WeightPatternCopyWith<$Res> {
  __$WeightPatternCopyWithImpl(this._self, this._then);

  final _WeightPattern _self;
  final $Res Function(_WeightPattern) _then;

/// Create a copy of WeightPattern
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? weeks = null,Object? coefficient = freezed,}) {
  return _then(_WeightPattern(
weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as int,coefficient: freezed == coefficient ? _self.coefficient : coefficient // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
