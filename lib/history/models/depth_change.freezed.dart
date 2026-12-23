// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'depth_change.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DepthChange {

/// The set it shows most in, counted from 1.
 int get set;/// Mean depth over the first and the last few reps of that set.
 int get from; int get to;
/// Create a copy of DepthChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DepthChangeCopyWith<DepthChange> get copyWith => _$DepthChangeCopyWithImpl<DepthChange>(this as DepthChange, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DepthChange&&(identical(other.set, set) || other.set == set)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to));
}


@override
int get hashCode => Object.hash(runtimeType,set,from,to);

@override
String toString() {
  return 'DepthChange(set: $set, from: $from, to: $to)';
}


}

/// @nodoc
abstract mixin class $DepthChangeCopyWith<$Res>  {
  factory $DepthChangeCopyWith(DepthChange value, $Res Function(DepthChange) _then) = _$DepthChangeCopyWithImpl;
@useResult
$Res call({
 int set, int from, int to
});




}
/// @nodoc
class _$DepthChangeCopyWithImpl<$Res>
    implements $DepthChangeCopyWith<$Res> {
  _$DepthChangeCopyWithImpl(this._self, this._then);

  final DepthChange _self;
  final $Res Function(DepthChange) _then;

/// Create a copy of DepthChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? set = null,Object? from = null,Object? to = null,}) {
  return _then(_self.copyWith(
set: null == set ? _self.set : set // ignore: cast_nullable_to_non_nullable
as int,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as int,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DepthChange].
extension DepthChangePatterns on DepthChange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DepthChange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DepthChange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DepthChange value)  $default,){
final _that = this;
switch (_that) {
case _DepthChange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DepthChange value)?  $default,){
final _that = this;
switch (_that) {
case _DepthChange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int set,  int from,  int to)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DepthChange() when $default != null:
return $default(_that.set,_that.from,_that.to);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int set,  int from,  int to)  $default,) {final _that = this;
switch (_that) {
case _DepthChange():
return $default(_that.set,_that.from,_that.to);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int set,  int from,  int to)?  $default,) {final _that = this;
switch (_that) {
case _DepthChange() when $default != null:
return $default(_that.set,_that.from,_that.to);case _:
  return null;

}
}

}

/// @nodoc


class _DepthChange extends DepthChange {
  const _DepthChange({required this.set, required this.from, required this.to}): super._();
  

/// The set it shows most in, counted from 1.
@override final  int set;
/// Mean depth over the first and the last few reps of that set.
@override final  int from;
@override final  int to;

/// Create a copy of DepthChange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DepthChangeCopyWith<_DepthChange> get copyWith => __$DepthChangeCopyWithImpl<_DepthChange>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DepthChange&&(identical(other.set, set) || other.set == set)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to));
}


@override
int get hashCode => Object.hash(runtimeType,set,from,to);

@override
String toString() {
  return 'DepthChange(set: $set, from: $from, to: $to)';
}


}

/// @nodoc
abstract mixin class _$DepthChangeCopyWith<$Res> implements $DepthChangeCopyWith<$Res> {
  factory _$DepthChangeCopyWith(_DepthChange value, $Res Function(_DepthChange) _then) = __$DepthChangeCopyWithImpl;
@override @useResult
$Res call({
 int set, int from, int to
});




}
/// @nodoc
class __$DepthChangeCopyWithImpl<$Res>
    implements _$DepthChangeCopyWith<$Res> {
  __$DepthChangeCopyWithImpl(this._self, this._then);

  final _DepthChange _self;
  final $Res Function(_DepthChange) _then;

/// Create a copy of DepthChange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? set = null,Object? from = null,Object? to = null,}) {
  return _then(_DepthChange(
set: null == set ? _self.set : set // ignore: cast_nullable_to_non_nullable
as int,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as int,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
