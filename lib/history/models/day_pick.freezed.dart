// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_pick.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DayPick {

 String get sessionId;/// Counted from 0 within the set.
 int? get rep;
/// Create a copy of DayPick
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayPickCopyWith<DayPick> get copyWith => _$DayPickCopyWithImpl<DayPick>(this as DayPick, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayPick&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.rep, rep) || other.rep == rep));
}


@override
int get hashCode => Object.hash(runtimeType,sessionId,rep);

@override
String toString() {
  return 'DayPick(sessionId: $sessionId, rep: $rep)';
}


}

/// @nodoc
abstract mixin class $DayPickCopyWith<$Res>  {
  factory $DayPickCopyWith(DayPick value, $Res Function(DayPick) _then) = _$DayPickCopyWithImpl;
@useResult
$Res call({
 String sessionId, int? rep
});




}
/// @nodoc
class _$DayPickCopyWithImpl<$Res>
    implements $DayPickCopyWith<$Res> {
  _$DayPickCopyWithImpl(this._self, this._then);

  final DayPick _self;
  final $Res Function(DayPick) _then;

/// Create a copy of DayPick
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sessionId = null,Object? rep = freezed,}) {
  return _then(_self.copyWith(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,rep: freezed == rep ? _self.rep : rep // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [DayPick].
extension DayPickPatterns on DayPick {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayPick value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayPick() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayPick value)  $default,){
final _that = this;
switch (_that) {
case _DayPick():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayPick value)?  $default,){
final _that = this;
switch (_that) {
case _DayPick() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sessionId,  int? rep)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayPick() when $default != null:
return $default(_that.sessionId,_that.rep);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sessionId,  int? rep)  $default,) {final _that = this;
switch (_that) {
case _DayPick():
return $default(_that.sessionId,_that.rep);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sessionId,  int? rep)?  $default,) {final _that = this;
switch (_that) {
case _DayPick() when $default != null:
return $default(_that.sessionId,_that.rep);case _:
  return null;

}
}

}

/// @nodoc


class _DayPick implements DayPick {
  const _DayPick({required this.sessionId, this.rep});
  

@override final  String sessionId;
/// Counted from 0 within the set.
@override final  int? rep;

/// Create a copy of DayPick
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayPickCopyWith<_DayPick> get copyWith => __$DayPickCopyWithImpl<_DayPick>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayPick&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.rep, rep) || other.rep == rep));
}


@override
int get hashCode => Object.hash(runtimeType,sessionId,rep);

@override
String toString() {
  return 'DayPick(sessionId: $sessionId, rep: $rep)';
}


}

/// @nodoc
abstract mixin class _$DayPickCopyWith<$Res> implements $DayPickCopyWith<$Res> {
  factory _$DayPickCopyWith(_DayPick value, $Res Function(_DayPick) _then) = __$DayPickCopyWithImpl;
@override @useResult
$Res call({
 String sessionId, int? rep
});




}
/// @nodoc
class __$DayPickCopyWithImpl<$Res>
    implements _$DayPickCopyWith<$Res> {
  __$DayPickCopyWithImpl(this._self, this._then);

  final _DayPick _self;
  final $Res Function(_DayPick) _then;

/// Create a copy of DayPick
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sessionId = null,Object? rep = freezed,}) {
  return _then(_DayPick(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,rep: freezed == rep ? _self.rep : rep // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
