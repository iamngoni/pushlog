// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'watch_today.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WatchToday {

 String get owner;/// `2026-08-28`
 String get day; int get reps;/// One number for each rep. See [levelOf].
 List<int> get marks;/// Both 0 when the plan asks for nothing today.
 int get sets; int get repsPerSet; List<WatchDay> get ahead;/// Reps from the watch that have arrived, or that arrived and were then
/// deleted. It can stop holding on to these.
 List<String> get kept;
/// Create a copy of WatchToday
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WatchTodayCopyWith<WatchToday> get copyWith => _$WatchTodayCopyWithImpl<WatchToday>(this as WatchToday, _$identity);

  /// Serializes this WatchToday to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WatchToday&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.day, day) || other.day == day)&&(identical(other.reps, reps) || other.reps == reps)&&const DeepCollectionEquality().equals(other.marks, marks)&&(identical(other.sets, sets) || other.sets == sets)&&(identical(other.repsPerSet, repsPerSet) || other.repsPerSet == repsPerSet)&&const DeepCollectionEquality().equals(other.ahead, ahead)&&const DeepCollectionEquality().equals(other.kept, kept));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,owner,day,reps,const DeepCollectionEquality().hash(marks),sets,repsPerSet,const DeepCollectionEquality().hash(ahead),const DeepCollectionEquality().hash(kept));

@override
String toString() {
  return 'WatchToday(owner: $owner, day: $day, reps: $reps, marks: $marks, sets: $sets, repsPerSet: $repsPerSet, ahead: $ahead, kept: $kept)';
}


}

/// @nodoc
abstract mixin class $WatchTodayCopyWith<$Res>  {
  factory $WatchTodayCopyWith(WatchToday value, $Res Function(WatchToday) _then) = _$WatchTodayCopyWithImpl;
@useResult
$Res call({
 String owner, String day, int reps, List<int> marks, int sets, int repsPerSet, List<WatchDay> ahead, List<String> kept
});




}
/// @nodoc
class _$WatchTodayCopyWithImpl<$Res>
    implements $WatchTodayCopyWith<$Res> {
  _$WatchTodayCopyWithImpl(this._self, this._then);

  final WatchToday _self;
  final $Res Function(WatchToday) _then;

/// Create a copy of WatchToday
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? owner = null,Object? day = null,Object? reps = null,Object? marks = null,Object? sets = null,Object? repsPerSet = null,Object? ahead = null,Object? kept = null,}) {
  return _then(_self.copyWith(
owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as String,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,marks: null == marks ? _self.marks : marks // ignore: cast_nullable_to_non_nullable
as List<int>,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as int,repsPerSet: null == repsPerSet ? _self.repsPerSet : repsPerSet // ignore: cast_nullable_to_non_nullable
as int,ahead: null == ahead ? _self.ahead : ahead // ignore: cast_nullable_to_non_nullable
as List<WatchDay>,kept: null == kept ? _self.kept : kept // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [WatchToday].
extension WatchTodayPatterns on WatchToday {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WatchToday value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WatchToday() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WatchToday value)  $default,){
final _that = this;
switch (_that) {
case _WatchToday():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WatchToday value)?  $default,){
final _that = this;
switch (_that) {
case _WatchToday() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String owner,  String day,  int reps,  List<int> marks,  int sets,  int repsPerSet,  List<WatchDay> ahead,  List<String> kept)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WatchToday() when $default != null:
return $default(_that.owner,_that.day,_that.reps,_that.marks,_that.sets,_that.repsPerSet,_that.ahead,_that.kept);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String owner,  String day,  int reps,  List<int> marks,  int sets,  int repsPerSet,  List<WatchDay> ahead,  List<String> kept)  $default,) {final _that = this;
switch (_that) {
case _WatchToday():
return $default(_that.owner,_that.day,_that.reps,_that.marks,_that.sets,_that.repsPerSet,_that.ahead,_that.kept);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String owner,  String day,  int reps,  List<int> marks,  int sets,  int repsPerSet,  List<WatchDay> ahead,  List<String> kept)?  $default,) {final _that = this;
switch (_that) {
case _WatchToday() when $default != null:
return $default(_that.owner,_that.day,_that.reps,_that.marks,_that.sets,_that.repsPerSet,_that.ahead,_that.kept);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WatchToday extends WatchToday {
  const _WatchToday({required this.owner, required this.day, required this.reps, final  List<int> marks = const <int>[], this.sets = 0, this.repsPerSet = 0, final  List<WatchDay> ahead = const <WatchDay>[], final  List<String> kept = const <String>[]}): _marks = marks,_ahead = ahead,_kept = kept,super._();
  factory _WatchToday.fromJson(Map<String, dynamic> json) => _$WatchTodayFromJson(json);

@override final  String owner;
/// `2026-08-28`
@override final  String day;
@override final  int reps;
/// One number for each rep. See [levelOf].
 final  List<int> _marks;
/// One number for each rep. See [levelOf].
@override@JsonKey() List<int> get marks {
  if (_marks is EqualUnmodifiableListView) return _marks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_marks);
}

/// Both 0 when the plan asks for nothing today.
@override@JsonKey() final  int sets;
@override@JsonKey() final  int repsPerSet;
 final  List<WatchDay> _ahead;
@override@JsonKey() List<WatchDay> get ahead {
  if (_ahead is EqualUnmodifiableListView) return _ahead;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ahead);
}

/// Reps from the watch that have arrived, or that arrived and were then
/// deleted. It can stop holding on to these.
 final  List<String> _kept;
/// Reps from the watch that have arrived, or that arrived and were then
/// deleted. It can stop holding on to these.
@override@JsonKey() List<String> get kept {
  if (_kept is EqualUnmodifiableListView) return _kept;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_kept);
}


/// Create a copy of WatchToday
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WatchTodayCopyWith<_WatchToday> get copyWith => __$WatchTodayCopyWithImpl<_WatchToday>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WatchTodayToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WatchToday&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.day, day) || other.day == day)&&(identical(other.reps, reps) || other.reps == reps)&&const DeepCollectionEquality().equals(other._marks, _marks)&&(identical(other.sets, sets) || other.sets == sets)&&(identical(other.repsPerSet, repsPerSet) || other.repsPerSet == repsPerSet)&&const DeepCollectionEquality().equals(other._ahead, _ahead)&&const DeepCollectionEquality().equals(other._kept, _kept));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,owner,day,reps,const DeepCollectionEquality().hash(_marks),sets,repsPerSet,const DeepCollectionEquality().hash(_ahead),const DeepCollectionEquality().hash(_kept));

@override
String toString() {
  return 'WatchToday(owner: $owner, day: $day, reps: $reps, marks: $marks, sets: $sets, repsPerSet: $repsPerSet, ahead: $ahead, kept: $kept)';
}


}

/// @nodoc
abstract mixin class _$WatchTodayCopyWith<$Res> implements $WatchTodayCopyWith<$Res> {
  factory _$WatchTodayCopyWith(_WatchToday value, $Res Function(_WatchToday) _then) = __$WatchTodayCopyWithImpl;
@override @useResult
$Res call({
 String owner, String day, int reps, List<int> marks, int sets, int repsPerSet, List<WatchDay> ahead, List<String> kept
});




}
/// @nodoc
class __$WatchTodayCopyWithImpl<$Res>
    implements _$WatchTodayCopyWith<$Res> {
  __$WatchTodayCopyWithImpl(this._self, this._then);

  final _WatchToday _self;
  final $Res Function(_WatchToday) _then;

/// Create a copy of WatchToday
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? owner = null,Object? day = null,Object? reps = null,Object? marks = null,Object? sets = null,Object? repsPerSet = null,Object? ahead = null,Object? kept = null,}) {
  return _then(_WatchToday(
owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as String,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,marks: null == marks ? _self._marks : marks // ignore: cast_nullable_to_non_nullable
as List<int>,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as int,repsPerSet: null == repsPerSet ? _self.repsPerSet : repsPerSet // ignore: cast_nullable_to_non_nullable
as int,ahead: null == ahead ? _self._ahead : ahead // ignore: cast_nullable_to_non_nullable
as List<WatchDay>,kept: null == kept ? _self._kept : kept // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
