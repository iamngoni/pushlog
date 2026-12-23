// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rep_mark.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RepMark {

 RepKind get kind;/// [shallowest] to [deepest], or null when it was not measured.
 int? get depth;/// Tenths of a second from the start of the rep to the top again.
 int? get tenths;
/// Create a copy of RepMark
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RepMarkCopyWith<RepMark> get copyWith => _$RepMarkCopyWithImpl<RepMark>(this as RepMark, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RepMark&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.depth, depth) || other.depth == depth)&&(identical(other.tenths, tenths) || other.tenths == tenths));
}


@override
int get hashCode => Object.hash(runtimeType,kind,depth,tenths);

@override
String toString() {
  return 'RepMark(kind: $kind, depth: $depth, tenths: $tenths)';
}


}

/// @nodoc
abstract mixin class $RepMarkCopyWith<$Res>  {
  factory $RepMarkCopyWith(RepMark value, $Res Function(RepMark) _then) = _$RepMarkCopyWithImpl;
@useResult
$Res call({
 RepKind kind, int? depth, int? tenths
});




}
/// @nodoc
class _$RepMarkCopyWithImpl<$Res>
    implements $RepMarkCopyWith<$Res> {
  _$RepMarkCopyWithImpl(this._self, this._then);

  final RepMark _self;
  final $Res Function(RepMark) _then;

/// Create a copy of RepMark
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? depth = freezed,Object? tenths = freezed,}) {
  return _then(_self.copyWith(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RepKind,depth: freezed == depth ? _self.depth : depth // ignore: cast_nullable_to_non_nullable
as int?,tenths: freezed == tenths ? _self.tenths : tenths // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [RepMark].
extension RepMarkPatterns on RepMark {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RepMark value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RepMark() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RepMark value)  $default,){
final _that = this;
switch (_that) {
case _RepMark():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RepMark value)?  $default,){
final _that = this;
switch (_that) {
case _RepMark() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RepKind kind,  int? depth,  int? tenths)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RepMark() when $default != null:
return $default(_that.kind,_that.depth,_that.tenths);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RepKind kind,  int? depth,  int? tenths)  $default,) {final _that = this;
switch (_that) {
case _RepMark():
return $default(_that.kind,_that.depth,_that.tenths);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RepKind kind,  int? depth,  int? tenths)?  $default,) {final _that = this;
switch (_that) {
case _RepMark() when $default != null:
return $default(_that.kind,_that.depth,_that.tenths);case _:
  return null;

}
}

}

/// @nodoc


class _RepMark extends RepMark {
  const _RepMark({required this.kind, this.depth, this.tenths}): super._();
  

@override final  RepKind kind;
/// [shallowest] to [deepest], or null when it was not measured.
@override final  int? depth;
/// Tenths of a second from the start of the rep to the top again.
@override final  int? tenths;

/// Create a copy of RepMark
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RepMarkCopyWith<_RepMark> get copyWith => __$RepMarkCopyWithImpl<_RepMark>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RepMark&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.depth, depth) || other.depth == depth)&&(identical(other.tenths, tenths) || other.tenths == tenths));
}


@override
int get hashCode => Object.hash(runtimeType,kind,depth,tenths);

@override
String toString() {
  return 'RepMark(kind: $kind, depth: $depth, tenths: $tenths)';
}


}

/// @nodoc
abstract mixin class _$RepMarkCopyWith<$Res> implements $RepMarkCopyWith<$Res> {
  factory _$RepMarkCopyWith(_RepMark value, $Res Function(_RepMark) _then) = __$RepMarkCopyWithImpl;
@override @useResult
$Res call({
 RepKind kind, int? depth, int? tenths
});




}
/// @nodoc
class __$RepMarkCopyWithImpl<$Res>
    implements _$RepMarkCopyWith<$Res> {
  __$RepMarkCopyWithImpl(this._self, this._then);

  final _RepMark _self;
  final $Res Function(_RepMark) _then;

/// Create a copy of RepMark
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? depth = freezed,Object? tenths = freezed,}) {
  return _then(_RepMark(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RepKind,depth: freezed == depth ? _self.depth : depth // ignore: cast_nullable_to_non_nullable
as int?,tenths: freezed == tenths ? _self.tenths : tenths // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
