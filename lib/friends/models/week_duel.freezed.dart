// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'week_duel.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WeekDuel {

 List<({DateTime day, int mine, int theirs})> get days;
/// Create a copy of WeekDuel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeekDuelCopyWith<WeekDuel> get copyWith => _$WeekDuelCopyWithImpl<WeekDuel>(this as WeekDuel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeekDuel&&const DeepCollectionEquality().equals(other.days, days));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(days));

@override
String toString() {
  return 'WeekDuel(days: $days)';
}


}

/// @nodoc
abstract mixin class $WeekDuelCopyWith<$Res>  {
  factory $WeekDuelCopyWith(WeekDuel value, $Res Function(WeekDuel) _then) = _$WeekDuelCopyWithImpl;
@useResult
$Res call({
 List<({DateTime day, int mine, int theirs})> days
});




}
/// @nodoc
class _$WeekDuelCopyWithImpl<$Res>
    implements $WeekDuelCopyWith<$Res> {
  _$WeekDuelCopyWithImpl(this._self, this._then);

  final WeekDuel _self;
  final $Res Function(WeekDuel) _then;

/// Create a copy of WeekDuel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? days = null,}) {
  return _then(_self.copyWith(
days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<({DateTime day, int mine, int theirs})>,
  ));
}

}


/// Adds pattern-matching-related methods to [WeekDuel].
extension WeekDuelPatterns on WeekDuel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeekDuel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeekDuel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeekDuel value)  $default,){
final _that = this;
switch (_that) {
case _WeekDuel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeekDuel value)?  $default,){
final _that = this;
switch (_that) {
case _WeekDuel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<({DateTime day, int mine, int theirs})> days)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeekDuel() when $default != null:
return $default(_that.days);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<({DateTime day, int mine, int theirs})> days)  $default,) {final _that = this;
switch (_that) {
case _WeekDuel():
return $default(_that.days);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<({DateTime day, int mine, int theirs})> days)?  $default,) {final _that = this;
switch (_that) {
case _WeekDuel() when $default != null:
return $default(_that.days);case _:
  return null;

}
}

}

/// @nodoc


class _WeekDuel extends WeekDuel {
  const _WeekDuel({required final  List<({DateTime day, int mine, int theirs})> days}): _days = days,super._();
  

 final  List<({DateTime day, int mine, int theirs})> _days;
@override List<({DateTime day, int mine, int theirs})> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}


/// Create a copy of WeekDuel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeekDuelCopyWith<_WeekDuel> get copyWith => __$WeekDuelCopyWithImpl<_WeekDuel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeekDuel&&const DeepCollectionEquality().equals(other._days, _days));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_days));

@override
String toString() {
  return 'WeekDuel(days: $days)';
}


}

/// @nodoc
abstract mixin class _$WeekDuelCopyWith<$Res> implements $WeekDuelCopyWith<$Res> {
  factory _$WeekDuelCopyWith(_WeekDuel value, $Res Function(_WeekDuel) _then) = __$WeekDuelCopyWithImpl;
@override @useResult
$Res call({
 List<({DateTime day, int mine, int theirs})> days
});




}
/// @nodoc
class __$WeekDuelCopyWithImpl<$Res>
    implements _$WeekDuelCopyWith<$Res> {
  __$WeekDuelCopyWithImpl(this._self, this._then);

  final _WeekDuel _self;
  final $Res Function(_WeekDuel) _then;

/// Create a copy of WeekDuel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? days = null,}) {
  return _then(_WeekDuel(
days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<({DateTime day, int mine, int theirs})>,
  ));
}


}

// dart format on
