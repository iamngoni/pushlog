// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settled_week.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SettledWeek {

 int get sets; int get repsPerSet; int get capacity;
/// Create a copy of SettledWeek
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettledWeekCopyWith<SettledWeek> get copyWith => _$SettledWeekCopyWithImpl<SettledWeek>(this as SettledWeek, _$identity);

  /// Serializes this SettledWeek to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettledWeek&&(identical(other.sets, sets) || other.sets == sets)&&(identical(other.repsPerSet, repsPerSet) || other.repsPerSet == repsPerSet)&&(identical(other.capacity, capacity) || other.capacity == capacity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sets,repsPerSet,capacity);

@override
String toString() {
  return 'SettledWeek(sets: $sets, repsPerSet: $repsPerSet, capacity: $capacity)';
}


}

/// @nodoc
abstract mixin class $SettledWeekCopyWith<$Res>  {
  factory $SettledWeekCopyWith(SettledWeek value, $Res Function(SettledWeek) _then) = _$SettledWeekCopyWithImpl;
@useResult
$Res call({
 int sets, int repsPerSet, int capacity
});




}
/// @nodoc
class _$SettledWeekCopyWithImpl<$Res>
    implements $SettledWeekCopyWith<$Res> {
  _$SettledWeekCopyWithImpl(this._self, this._then);

  final SettledWeek _self;
  final $Res Function(SettledWeek) _then;

/// Create a copy of SettledWeek
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sets = null,Object? repsPerSet = null,Object? capacity = null,}) {
  return _then(_self.copyWith(
sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as int,repsPerSet: null == repsPerSet ? _self.repsPerSet : repsPerSet // ignore: cast_nullable_to_non_nullable
as int,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SettledWeek].
extension SettledWeekPatterns on SettledWeek {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SettledWeek value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SettledWeek() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SettledWeek value)  $default,){
final _that = this;
switch (_that) {
case _SettledWeek():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SettledWeek value)?  $default,){
final _that = this;
switch (_that) {
case _SettledWeek() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int sets,  int repsPerSet,  int capacity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SettledWeek() when $default != null:
return $default(_that.sets,_that.repsPerSet,_that.capacity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int sets,  int repsPerSet,  int capacity)  $default,) {final _that = this;
switch (_that) {
case _SettledWeek():
return $default(_that.sets,_that.repsPerSet,_that.capacity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int sets,  int repsPerSet,  int capacity)?  $default,) {final _that = this;
switch (_that) {
case _SettledWeek() when $default != null:
return $default(_that.sets,_that.repsPerSet,_that.capacity);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SettledWeek implements SettledWeek {
  const _SettledWeek({required this.sets, required this.repsPerSet, required this.capacity});
  factory _SettledWeek.fromJson(Map<String, dynamic> json) => _$SettledWeekFromJson(json);

@override final  int sets;
@override final  int repsPerSet;
@override final  int capacity;

/// Create a copy of SettledWeek
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettledWeekCopyWith<_SettledWeek> get copyWith => __$SettledWeekCopyWithImpl<_SettledWeek>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SettledWeekToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettledWeek&&(identical(other.sets, sets) || other.sets == sets)&&(identical(other.repsPerSet, repsPerSet) || other.repsPerSet == repsPerSet)&&(identical(other.capacity, capacity) || other.capacity == capacity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sets,repsPerSet,capacity);

@override
String toString() {
  return 'SettledWeek(sets: $sets, repsPerSet: $repsPerSet, capacity: $capacity)';
}


}

/// @nodoc
abstract mixin class _$SettledWeekCopyWith<$Res> implements $SettledWeekCopyWith<$Res> {
  factory _$SettledWeekCopyWith(_SettledWeek value, $Res Function(_SettledWeek) _then) = __$SettledWeekCopyWithImpl;
@override @useResult
$Res call({
 int sets, int repsPerSet, int capacity
});




}
/// @nodoc
class __$SettledWeekCopyWithImpl<$Res>
    implements _$SettledWeekCopyWith<$Res> {
  __$SettledWeekCopyWithImpl(this._self, this._then);

  final _SettledWeek _self;
  final $Res Function(_SettledWeek) _then;

/// Create a copy of SettledWeek
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sets = null,Object? repsPerSet = null,Object? capacity = null,}) {
  return _then(_SettledWeek(
sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as int,repsPerSet: null == repsPerSet ? _self.repsPerSet : repsPerSet // ignore: cast_nullable_to_non_nullable
as int,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
