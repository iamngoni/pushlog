// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'watch_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WatchEntry {

 String get id; int get reps;/// Milliseconds since 1970.
 int get at;/// Whose reps they are. A watch can still be holding some from someone
/// who has since signed out of the phone.
 String? get owner;
/// Create a copy of WatchEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WatchEntryCopyWith<WatchEntry> get copyWith => _$WatchEntryCopyWithImpl<WatchEntry>(this as WatchEntry, _$identity);

  /// Serializes this WatchEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WatchEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.at, at) || other.at == at)&&(identical(other.owner, owner) || other.owner == owner));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,reps,at,owner);

@override
String toString() {
  return 'WatchEntry(id: $id, reps: $reps, at: $at, owner: $owner)';
}


}

/// @nodoc
abstract mixin class $WatchEntryCopyWith<$Res>  {
  factory $WatchEntryCopyWith(WatchEntry value, $Res Function(WatchEntry) _then) = _$WatchEntryCopyWithImpl;
@useResult
$Res call({
 String id, int reps, int at, String? owner
});




}
/// @nodoc
class _$WatchEntryCopyWithImpl<$Res>
    implements $WatchEntryCopyWith<$Res> {
  _$WatchEntryCopyWithImpl(this._self, this._then);

  final WatchEntry _self;
  final $Res Function(WatchEntry) _then;

/// Create a copy of WatchEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? reps = null,Object? at = null,Object? owner = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as int,owner: freezed == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WatchEntry].
extension WatchEntryPatterns on WatchEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WatchEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WatchEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WatchEntry value)  $default,){
final _that = this;
switch (_that) {
case _WatchEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WatchEntry value)?  $default,){
final _that = this;
switch (_that) {
case _WatchEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int reps,  int at,  String? owner)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WatchEntry() when $default != null:
return $default(_that.id,_that.reps,_that.at,_that.owner);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int reps,  int at,  String? owner)  $default,) {final _that = this;
switch (_that) {
case _WatchEntry():
return $default(_that.id,_that.reps,_that.at,_that.owner);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int reps,  int at,  String? owner)?  $default,) {final _that = this;
switch (_that) {
case _WatchEntry() when $default != null:
return $default(_that.id,_that.reps,_that.at,_that.owner);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WatchEntry extends WatchEntry {
  const _WatchEntry({required this.id, required this.reps, required this.at, this.owner}): super._();
  factory _WatchEntry.fromJson(Map<String, dynamic> json) => _$WatchEntryFromJson(json);

@override final  String id;
@override final  int reps;
/// Milliseconds since 1970.
@override final  int at;
/// Whose reps they are. A watch can still be holding some from someone
/// who has since signed out of the phone.
@override final  String? owner;

/// Create a copy of WatchEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WatchEntryCopyWith<_WatchEntry> get copyWith => __$WatchEntryCopyWithImpl<_WatchEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WatchEntryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WatchEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.at, at) || other.at == at)&&(identical(other.owner, owner) || other.owner == owner));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,reps,at,owner);

@override
String toString() {
  return 'WatchEntry(id: $id, reps: $reps, at: $at, owner: $owner)';
}


}

/// @nodoc
abstract mixin class _$WatchEntryCopyWith<$Res> implements $WatchEntryCopyWith<$Res> {
  factory _$WatchEntryCopyWith(_WatchEntry value, $Res Function(_WatchEntry) _then) = __$WatchEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, int reps, int at, String? owner
});




}
/// @nodoc
class __$WatchEntryCopyWithImpl<$Res>
    implements _$WatchEntryCopyWith<$Res> {
  __$WatchEntryCopyWithImpl(this._self, this._then);

  final _WatchEntry _self;
  final $Res Function(_WatchEntry) _then;

/// Create a copy of WatchEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? reps = null,Object? at = null,Object? owner = freezed,}) {
  return _then(_WatchEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as int,owner: freezed == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
