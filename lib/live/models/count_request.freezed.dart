// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'count_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CountRequest {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountRequest);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CountRequest()';
}


}

/// @nodoc
class $CountRequestCopyWith<$Res>  {
$CountRequestCopyWith(CountRequest _, $Res Function(CountRequest) __);
}


/// Adds pattern-matching-related methods to [CountRequest].
extension CountRequestPatterns on CountRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CountSet value)?  set,TResult Function( CountExtra value)?  extra,TResult Function( CountTest value)?  test,TResult Function( CountBaseline value)?  baseline,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CountSet() when set != null:
return set(_that);case CountExtra() when extra != null:
return extra(_that);case CountTest() when test != null:
return test(_that);case CountBaseline() when baseline != null:
return baseline(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CountSet value)  set,required TResult Function( CountExtra value)  extra,required TResult Function( CountTest value)  test,required TResult Function( CountBaseline value)  baseline,}){
final _that = this;
switch (_that) {
case CountSet():
return set(_that);case CountExtra():
return extra(_that);case CountTest():
return test(_that);case CountBaseline():
return baseline(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CountSet value)?  set,TResult? Function( CountExtra value)?  extra,TResult? Function( CountTest value)?  test,TResult? Function( CountBaseline value)?  baseline,}){
final _that = this;
switch (_that) {
case CountSet() when set != null:
return set(_that);case CountExtra() when extra != null:
return extra(_that);case CountTest() when test != null:
return test(_that);case CountBaseline() when baseline != null:
return baseline(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int number,  int target)?  set,TResult Function()?  extra,TResult Function()?  test,TResult Function()?  baseline,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CountSet() when set != null:
return set(_that.number,_that.target);case CountExtra() when extra != null:
return extra();case CountTest() when test != null:
return test();case CountBaseline() when baseline != null:
return baseline();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int number,  int target)  set,required TResult Function()  extra,required TResult Function()  test,required TResult Function()  baseline,}) {final _that = this;
switch (_that) {
case CountSet():
return set(_that.number,_that.target);case CountExtra():
return extra();case CountTest():
return test();case CountBaseline():
return baseline();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int number,  int target)?  set,TResult? Function()?  extra,TResult? Function()?  test,TResult? Function()?  baseline,}) {final _that = this;
switch (_that) {
case CountSet() when set != null:
return set(_that.number,_that.target);case CountExtra() when extra != null:
return extra();case CountTest() when test != null:
return test();case CountBaseline() when baseline != null:
return baseline();case _:
  return null;

}
}

}

/// @nodoc


class CountSet extends CountRequest {
  const CountSet({required this.number, required this.target}): super._();
  

 final  int number;
/// Reps still to go in it.
 final  int target;

/// Create a copy of CountRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CountSetCopyWith<CountSet> get copyWith => _$CountSetCopyWithImpl<CountSet>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountSet&&(identical(other.number, number) || other.number == number)&&(identical(other.target, target) || other.target == target));
}


@override
int get hashCode => Object.hash(runtimeType,number,target);

@override
String toString() {
  return 'CountRequest.set(number: $number, target: $target)';
}


}

/// @nodoc
abstract mixin class $CountSetCopyWith<$Res> implements $CountRequestCopyWith<$Res> {
  factory $CountSetCopyWith(CountSet value, $Res Function(CountSet) _then) = _$CountSetCopyWithImpl;
@useResult
$Res call({
 int number, int target
});




}
/// @nodoc
class _$CountSetCopyWithImpl<$Res>
    implements $CountSetCopyWith<$Res> {
  _$CountSetCopyWithImpl(this._self, this._then);

  final CountSet _self;
  final $Res Function(CountSet) _then;

/// Create a copy of CountRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? number = null,Object? target = null,}) {
  return _then(CountSet(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class CountExtra extends CountRequest {
  const CountExtra(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountExtra);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CountRequest.extra()';
}


}




/// @nodoc


class CountTest extends CountRequest {
  const CountTest(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountTest);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CountRequest.test()';
}


}




/// @nodoc


class CountBaseline extends CountRequest {
  const CountBaseline(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountBaseline);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CountRequest.baseline()';
}


}




// dart format on
