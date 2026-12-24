// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'best_test.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BestTest {

 DateTime get date; int get reps;
/// Create a copy of BestTest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BestTestCopyWith<BestTest> get copyWith => _$BestTestCopyWithImpl<BestTest>(this as BestTest, _$identity);

  /// Serializes this BestTest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BestTest&&(identical(other.date, date) || other.date == date)&&(identical(other.reps, reps) || other.reps == reps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,date,reps);

@override
String toString() {
  return 'BestTest(date: $date, reps: $reps)';
}


}

/// @nodoc
abstract mixin class $BestTestCopyWith<$Res>  {
  factory $BestTestCopyWith(BestTest value, $Res Function(BestTest) _then) = _$BestTestCopyWithImpl;
@useResult
$Res call({
 DateTime date, int reps
});




}
/// @nodoc
class _$BestTestCopyWithImpl<$Res>
    implements $BestTestCopyWith<$Res> {
  _$BestTestCopyWithImpl(this._self, this._then);

  final BestTest _self;
  final $Res Function(BestTest) _then;

/// Create a copy of BestTest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? reps = null,}) {
  return _then(_self.copyWith(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BestTest].
extension BestTestPatterns on BestTest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BestTest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BestTest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BestTest value)  $default,){
final _that = this;
switch (_that) {
case _BestTest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BestTest value)?  $default,){
final _that = this;
switch (_that) {
case _BestTest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  int reps)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BestTest() when $default != null:
return $default(_that.date,_that.reps);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  int reps)  $default,) {final _that = this;
switch (_that) {
case _BestTest():
return $default(_that.date,_that.reps);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  int reps)?  $default,) {final _that = this;
switch (_that) {
case _BestTest() when $default != null:
return $default(_that.date,_that.reps);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BestTest implements BestTest {
  const _BestTest({required this.date, required this.reps});
  factory _BestTest.fromJson(Map<String, dynamic> json) => _$BestTestFromJson(json);

@override final  DateTime date;
@override final  int reps;

/// Create a copy of BestTest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BestTestCopyWith<_BestTest> get copyWith => __$BestTestCopyWithImpl<_BestTest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BestTestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BestTest&&(identical(other.date, date) || other.date == date)&&(identical(other.reps, reps) || other.reps == reps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,date,reps);

@override
String toString() {
  return 'BestTest(date: $date, reps: $reps)';
}


}

/// @nodoc
abstract mixin class _$BestTestCopyWith<$Res> implements $BestTestCopyWith<$Res> {
  factory _$BestTestCopyWith(_BestTest value, $Res Function(_BestTest) _then) = __$BestTestCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, int reps
});




}
/// @nodoc
class __$BestTestCopyWithImpl<$Res>
    implements _$BestTestCopyWith<$Res> {
  __$BestTestCopyWithImpl(this._self, this._then);

  final _BestTest _self;
  final $Res Function(_BestTest) _then;

/// Create a copy of BestTest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? reps = null,}) {
  return _then(_BestTest(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
