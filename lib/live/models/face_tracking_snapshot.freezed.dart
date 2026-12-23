// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'face_tracking_snapshot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FaceTrackingSnapshot {

 FaceTrackingPhase get phase;/// Every rep so far, with how deep it went and how long it took.
 List<RepMark> get marks; FaceRepIssue get issue;/// How close the face is, as a multiple of its size at the top of a rep.
/// Null before the top has been measured.
 double? get closeness;/// Deep enough to count, once the person is back at the top.
 bool get isDown;/// This frame came back up from a rep too shallow to count.
 bool get isMissedRep;
/// Create a copy of FaceTrackingSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FaceTrackingSnapshotCopyWith<FaceTrackingSnapshot> get copyWith => _$FaceTrackingSnapshotCopyWithImpl<FaceTrackingSnapshot>(this as FaceTrackingSnapshot, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FaceTrackingSnapshot&&(identical(other.phase, phase) || other.phase == phase)&&const DeepCollectionEquality().equals(other.marks, marks)&&(identical(other.issue, issue) || other.issue == issue)&&(identical(other.closeness, closeness) || other.closeness == closeness)&&(identical(other.isDown, isDown) || other.isDown == isDown)&&(identical(other.isMissedRep, isMissedRep) || other.isMissedRep == isMissedRep));
}


@override
int get hashCode => Object.hash(runtimeType,phase,const DeepCollectionEquality().hash(marks),issue,closeness,isDown,isMissedRep);

@override
String toString() {
  return 'FaceTrackingSnapshot(phase: $phase, marks: $marks, issue: $issue, closeness: $closeness, isDown: $isDown, isMissedRep: $isMissedRep)';
}


}

/// @nodoc
abstract mixin class $FaceTrackingSnapshotCopyWith<$Res>  {
  factory $FaceTrackingSnapshotCopyWith(FaceTrackingSnapshot value, $Res Function(FaceTrackingSnapshot) _then) = _$FaceTrackingSnapshotCopyWithImpl;
@useResult
$Res call({
 FaceTrackingPhase phase, List<RepMark> marks, FaceRepIssue issue, double? closeness, bool isDown, bool isMissedRep
});




}
/// @nodoc
class _$FaceTrackingSnapshotCopyWithImpl<$Res>
    implements $FaceTrackingSnapshotCopyWith<$Res> {
  _$FaceTrackingSnapshotCopyWithImpl(this._self, this._then);

  final FaceTrackingSnapshot _self;
  final $Res Function(FaceTrackingSnapshot) _then;

/// Create a copy of FaceTrackingSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? marks = null,Object? issue = null,Object? closeness = freezed,Object? isDown = null,Object? isMissedRep = null,}) {
  return _then(_self.copyWith(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as FaceTrackingPhase,marks: null == marks ? _self.marks : marks // ignore: cast_nullable_to_non_nullable
as List<RepMark>,issue: null == issue ? _self.issue : issue // ignore: cast_nullable_to_non_nullable
as FaceRepIssue,closeness: freezed == closeness ? _self.closeness : closeness // ignore: cast_nullable_to_non_nullable
as double?,isDown: null == isDown ? _self.isDown : isDown // ignore: cast_nullable_to_non_nullable
as bool,isMissedRep: null == isMissedRep ? _self.isMissedRep : isMissedRep // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FaceTrackingSnapshot].
extension FaceTrackingSnapshotPatterns on FaceTrackingSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FaceTrackingSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FaceTrackingSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FaceTrackingSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _FaceTrackingSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FaceTrackingSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _FaceTrackingSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( FaceTrackingPhase phase,  List<RepMark> marks,  FaceRepIssue issue,  double? closeness,  bool isDown,  bool isMissedRep)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FaceTrackingSnapshot() when $default != null:
return $default(_that.phase,_that.marks,_that.issue,_that.closeness,_that.isDown,_that.isMissedRep);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( FaceTrackingPhase phase,  List<RepMark> marks,  FaceRepIssue issue,  double? closeness,  bool isDown,  bool isMissedRep)  $default,) {final _that = this;
switch (_that) {
case _FaceTrackingSnapshot():
return $default(_that.phase,_that.marks,_that.issue,_that.closeness,_that.isDown,_that.isMissedRep);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( FaceTrackingPhase phase,  List<RepMark> marks,  FaceRepIssue issue,  double? closeness,  bool isDown,  bool isMissedRep)?  $default,) {final _that = this;
switch (_that) {
case _FaceTrackingSnapshot() when $default != null:
return $default(_that.phase,_that.marks,_that.issue,_that.closeness,_that.isDown,_that.isMissedRep);case _:
  return null;

}
}

}

/// @nodoc


class _FaceTrackingSnapshot extends FaceTrackingSnapshot {
  const _FaceTrackingSnapshot({this.phase = FaceTrackingPhase.idle, final  List<RepMark> marks = const <RepMark>[], this.issue = FaceRepIssue.none, this.closeness, this.isDown = false, this.isMissedRep = false}): _marks = marks,super._();
  

@override@JsonKey() final  FaceTrackingPhase phase;
/// Every rep so far, with how deep it went and how long it took.
 final  List<RepMark> _marks;
/// Every rep so far, with how deep it went and how long it took.
@override@JsonKey() List<RepMark> get marks {
  if (_marks is EqualUnmodifiableListView) return _marks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_marks);
}

@override@JsonKey() final  FaceRepIssue issue;
/// How close the face is, as a multiple of its size at the top of a rep.
/// Null before the top has been measured.
@override final  double? closeness;
/// Deep enough to count, once the person is back at the top.
@override@JsonKey() final  bool isDown;
/// This frame came back up from a rep too shallow to count.
@override@JsonKey() final  bool isMissedRep;

/// Create a copy of FaceTrackingSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FaceTrackingSnapshotCopyWith<_FaceTrackingSnapshot> get copyWith => __$FaceTrackingSnapshotCopyWithImpl<_FaceTrackingSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FaceTrackingSnapshot&&(identical(other.phase, phase) || other.phase == phase)&&const DeepCollectionEquality().equals(other._marks, _marks)&&(identical(other.issue, issue) || other.issue == issue)&&(identical(other.closeness, closeness) || other.closeness == closeness)&&(identical(other.isDown, isDown) || other.isDown == isDown)&&(identical(other.isMissedRep, isMissedRep) || other.isMissedRep == isMissedRep));
}


@override
int get hashCode => Object.hash(runtimeType,phase,const DeepCollectionEquality().hash(_marks),issue,closeness,isDown,isMissedRep);

@override
String toString() {
  return 'FaceTrackingSnapshot(phase: $phase, marks: $marks, issue: $issue, closeness: $closeness, isDown: $isDown, isMissedRep: $isMissedRep)';
}


}

/// @nodoc
abstract mixin class _$FaceTrackingSnapshotCopyWith<$Res> implements $FaceTrackingSnapshotCopyWith<$Res> {
  factory _$FaceTrackingSnapshotCopyWith(_FaceTrackingSnapshot value, $Res Function(_FaceTrackingSnapshot) _then) = __$FaceTrackingSnapshotCopyWithImpl;
@override @useResult
$Res call({
 FaceTrackingPhase phase, List<RepMark> marks, FaceRepIssue issue, double? closeness, bool isDown, bool isMissedRep
});




}
/// @nodoc
class __$FaceTrackingSnapshotCopyWithImpl<$Res>
    implements _$FaceTrackingSnapshotCopyWith<$Res> {
  __$FaceTrackingSnapshotCopyWithImpl(this._self, this._then);

  final _FaceTrackingSnapshot _self;
  final $Res Function(_FaceTrackingSnapshot) _then;

/// Create a copy of FaceTrackingSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? marks = null,Object? issue = null,Object? closeness = freezed,Object? isDown = null,Object? isMissedRep = null,}) {
  return _then(_FaceTrackingSnapshot(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as FaceTrackingPhase,marks: null == marks ? _self._marks : marks // ignore: cast_nullable_to_non_nullable
as List<RepMark>,issue: null == issue ? _self.issue : issue // ignore: cast_nullable_to_non_nullable
as FaceRepIssue,closeness: freezed == closeness ? _self.closeness : closeness // ignore: cast_nullable_to_non_nullable
as double?,isDown: null == isDown ? _self.isDown : isDown // ignore: cast_nullable_to_non_nullable
as bool,isMissedRep: null == isMissedRep ? _self.isMissedRep : isMissedRep // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
