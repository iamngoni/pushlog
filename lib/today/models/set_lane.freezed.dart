// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'set_lane.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SetLane {

/// Counted from 1, the way people say it.
 int get number; int get target; List<RepMark> get done;/// When its last rep was saved. Null until the set is full.
 DateTime? get finishedAt;
/// Create a copy of SetLane
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetLaneCopyWith<SetLane> get copyWith => _$SetLaneCopyWithImpl<SetLane>(this as SetLane, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetLane&&(identical(other.number, number) || other.number == number)&&(identical(other.target, target) || other.target == target)&&const DeepCollectionEquality().equals(other.done, done)&&(identical(other.finishedAt, finishedAt) || other.finishedAt == finishedAt));
}


@override
int get hashCode => Object.hash(runtimeType,number,target,const DeepCollectionEquality().hash(done),finishedAt);

@override
String toString() {
  return 'SetLane(number: $number, target: $target, done: $done, finishedAt: $finishedAt)';
}


}

/// @nodoc
abstract mixin class $SetLaneCopyWith<$Res>  {
  factory $SetLaneCopyWith(SetLane value, $Res Function(SetLane) _then) = _$SetLaneCopyWithImpl;
@useResult
$Res call({
 int number, int target, List<RepMark> done, DateTime? finishedAt
});




}
/// @nodoc
class _$SetLaneCopyWithImpl<$Res>
    implements $SetLaneCopyWith<$Res> {
  _$SetLaneCopyWithImpl(this._self, this._then);

  final SetLane _self;
  final $Res Function(SetLane) _then;

/// Create a copy of SetLane
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? number = null,Object? target = null,Object? done = null,Object? finishedAt = freezed,}) {
  return _then(_self.copyWith(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as int,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as List<RepMark>,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [SetLane].
extension SetLanePatterns on SetLane {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SetLane value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SetLane() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SetLane value)  $default,){
final _that = this;
switch (_that) {
case _SetLane():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SetLane value)?  $default,){
final _that = this;
switch (_that) {
case _SetLane() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int number,  int target,  List<RepMark> done,  DateTime? finishedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SetLane() when $default != null:
return $default(_that.number,_that.target,_that.done,_that.finishedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int number,  int target,  List<RepMark> done,  DateTime? finishedAt)  $default,) {final _that = this;
switch (_that) {
case _SetLane():
return $default(_that.number,_that.target,_that.done,_that.finishedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int number,  int target,  List<RepMark> done,  DateTime? finishedAt)?  $default,) {final _that = this;
switch (_that) {
case _SetLane() when $default != null:
return $default(_that.number,_that.target,_that.done,_that.finishedAt);case _:
  return null;

}
}

}

/// @nodoc


class _SetLane extends SetLane {
  const _SetLane({required this.number, required this.target, final  List<RepMark> done = const <RepMark>[], this.finishedAt}): _done = done,super._();
  

/// Counted from 1, the way people say it.
@override final  int number;
@override final  int target;
 final  List<RepMark> _done;
@override@JsonKey() List<RepMark> get done {
  if (_done is EqualUnmodifiableListView) return _done;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_done);
}

/// When its last rep was saved. Null until the set is full.
@override final  DateTime? finishedAt;

/// Create a copy of SetLane
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetLaneCopyWith<_SetLane> get copyWith => __$SetLaneCopyWithImpl<_SetLane>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetLane&&(identical(other.number, number) || other.number == number)&&(identical(other.target, target) || other.target == target)&&const DeepCollectionEquality().equals(other._done, _done)&&(identical(other.finishedAt, finishedAt) || other.finishedAt == finishedAt));
}


@override
int get hashCode => Object.hash(runtimeType,number,target,const DeepCollectionEquality().hash(_done),finishedAt);

@override
String toString() {
  return 'SetLane(number: $number, target: $target, done: $done, finishedAt: $finishedAt)';
}


}

/// @nodoc
abstract mixin class _$SetLaneCopyWith<$Res> implements $SetLaneCopyWith<$Res> {
  factory _$SetLaneCopyWith(_SetLane value, $Res Function(_SetLane) _then) = __$SetLaneCopyWithImpl;
@override @useResult
$Res call({
 int number, int target, List<RepMark> done, DateTime? finishedAt
});




}
/// @nodoc
class __$SetLaneCopyWithImpl<$Res>
    implements _$SetLaneCopyWith<$Res> {
  __$SetLaneCopyWithImpl(this._self, this._then);

  final _SetLane _self;
  final $Res Function(_SetLane) _then;

/// Create a copy of SetLane
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? number = null,Object? target = null,Object? done = null,Object? finishedAt = freezed,}) {
  return _then(_SetLane(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as int,done: null == done ? _self._done : done // ignore: cast_nullable_to_non_nullable
as List<RepMark>,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
