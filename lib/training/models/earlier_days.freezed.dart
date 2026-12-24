// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'earlier_days.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EarlierDays {

/// The first day they no longer hold for.
 DateTime get until;/// 1 for Monday to 7 for Sunday.
 List<int> get weekdays;
/// Create a copy of EarlierDays
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EarlierDaysCopyWith<EarlierDays> get copyWith => _$EarlierDaysCopyWithImpl<EarlierDays>(this as EarlierDays, _$identity);

  /// Serializes this EarlierDays to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EarlierDays&&(identical(other.until, until) || other.until == until)&&const DeepCollectionEquality().equals(other.weekdays, weekdays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,until,const DeepCollectionEquality().hash(weekdays));

@override
String toString() {
  return 'EarlierDays(until: $until, weekdays: $weekdays)';
}


}

/// @nodoc
abstract mixin class $EarlierDaysCopyWith<$Res>  {
  factory $EarlierDaysCopyWith(EarlierDays value, $Res Function(EarlierDays) _then) = _$EarlierDaysCopyWithImpl;
@useResult
$Res call({
 DateTime until, List<int> weekdays
});




}
/// @nodoc
class _$EarlierDaysCopyWithImpl<$Res>
    implements $EarlierDaysCopyWith<$Res> {
  _$EarlierDaysCopyWithImpl(this._self, this._then);

  final EarlierDays _self;
  final $Res Function(EarlierDays) _then;

/// Create a copy of EarlierDays
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? until = null,Object? weekdays = null,}) {
  return _then(_self.copyWith(
until: null == until ? _self.until : until // ignore: cast_nullable_to_non_nullable
as DateTime,weekdays: null == weekdays ? _self.weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [EarlierDays].
extension EarlierDaysPatterns on EarlierDays {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EarlierDays value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EarlierDays() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EarlierDays value)  $default,){
final _that = this;
switch (_that) {
case _EarlierDays():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EarlierDays value)?  $default,){
final _that = this;
switch (_that) {
case _EarlierDays() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime until,  List<int> weekdays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EarlierDays() when $default != null:
return $default(_that.until,_that.weekdays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime until,  List<int> weekdays)  $default,) {final _that = this;
switch (_that) {
case _EarlierDays():
return $default(_that.until,_that.weekdays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime until,  List<int> weekdays)?  $default,) {final _that = this;
switch (_that) {
case _EarlierDays() when $default != null:
return $default(_that.until,_that.weekdays);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EarlierDays implements EarlierDays {
  const _EarlierDays({required this.until, required final  List<int> weekdays}): _weekdays = weekdays;
  factory _EarlierDays.fromJson(Map<String, dynamic> json) => _$EarlierDaysFromJson(json);

/// The first day they no longer hold for.
@override final  DateTime until;
/// 1 for Monday to 7 for Sunday.
 final  List<int> _weekdays;
/// 1 for Monday to 7 for Sunday.
@override List<int> get weekdays {
  if (_weekdays is EqualUnmodifiableListView) return _weekdays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weekdays);
}


/// Create a copy of EarlierDays
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EarlierDaysCopyWith<_EarlierDays> get copyWith => __$EarlierDaysCopyWithImpl<_EarlierDays>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EarlierDaysToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EarlierDays&&(identical(other.until, until) || other.until == until)&&const DeepCollectionEquality().equals(other._weekdays, _weekdays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,until,const DeepCollectionEquality().hash(_weekdays));

@override
String toString() {
  return 'EarlierDays(until: $until, weekdays: $weekdays)';
}


}

/// @nodoc
abstract mixin class _$EarlierDaysCopyWith<$Res> implements $EarlierDaysCopyWith<$Res> {
  factory _$EarlierDaysCopyWith(_EarlierDays value, $Res Function(_EarlierDays) _then) = __$EarlierDaysCopyWithImpl;
@override @useResult
$Res call({
 DateTime until, List<int> weekdays
});




}
/// @nodoc
class __$EarlierDaysCopyWithImpl<$Res>
    implements _$EarlierDaysCopyWith<$Res> {
  __$EarlierDaysCopyWithImpl(this._self, this._then);

  final _EarlierDays _self;
  final $Res Function(_EarlierDays) _then;

/// Create a copy of EarlierDays
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? until = null,Object? weekdays = null,}) {
  return _then(_EarlierDays(
until: null == until ? _self.until : until // ignore: cast_nullable_to_non_nullable
as DateTime,weekdays: null == weekdays ? _self._weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}

// dart format on
