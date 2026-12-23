// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'counting_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CountingEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CountingEvent()';
}


}

/// @nodoc
class $CountingEventCopyWith<$Res>  {
$CountingEventCopyWith(CountingEvent _, $Res Function(CountingEvent) __);
}


/// Adds pattern-matching-related methods to [CountingEvent].
extension CountingEventPatterns on CountingEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CountingOpened value)?  opened,TResult Function( CountingPhoneTurned value)?  phoneTurned,TResult Function( CountingTiltAccepted value)?  tiltAccepted,TResult Function( CountingFrameSeen value)?  frameSeen,TResult Function( CountingWatchReported value)?  watchReported,TResult Function( CountingTicked value)?  ticked,TResult Function( CountingMeasuredAgain value)?  measuredAgain,TResult Function( CountingByHandChosen value)?  byHandChosen,TResult Function( CountingRepsAdded value)?  repsAdded,TResult Function( CountingPaused value)?  paused,TResult Function( CountingResumed value)?  resumed,TResult Function( CountingEnded value)?  ended,TResult Function( CountingCountFixed value)?  countFixed,TResult Function( CountingEffortChosen value)?  effortChosen,TResult Function( CountingSaved value)?  saved,TResult Function( CountingDiscarded value)?  discarded,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CountingOpened() when opened != null:
return opened(_that);case CountingPhoneTurned() when phoneTurned != null:
return phoneTurned(_that);case CountingTiltAccepted() when tiltAccepted != null:
return tiltAccepted(_that);case CountingFrameSeen() when frameSeen != null:
return frameSeen(_that);case CountingWatchReported() when watchReported != null:
return watchReported(_that);case CountingTicked() when ticked != null:
return ticked(_that);case CountingMeasuredAgain() when measuredAgain != null:
return measuredAgain(_that);case CountingByHandChosen() when byHandChosen != null:
return byHandChosen(_that);case CountingRepsAdded() when repsAdded != null:
return repsAdded(_that);case CountingPaused() when paused != null:
return paused(_that);case CountingResumed() when resumed != null:
return resumed(_that);case CountingEnded() when ended != null:
return ended(_that);case CountingCountFixed() when countFixed != null:
return countFixed(_that);case CountingEffortChosen() when effortChosen != null:
return effortChosen(_that);case CountingSaved() when saved != null:
return saved(_that);case CountingDiscarded() when discarded != null:
return discarded(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CountingOpened value)  opened,required TResult Function( CountingPhoneTurned value)  phoneTurned,required TResult Function( CountingTiltAccepted value)  tiltAccepted,required TResult Function( CountingFrameSeen value)  frameSeen,required TResult Function( CountingWatchReported value)  watchReported,required TResult Function( CountingTicked value)  ticked,required TResult Function( CountingMeasuredAgain value)  measuredAgain,required TResult Function( CountingByHandChosen value)  byHandChosen,required TResult Function( CountingRepsAdded value)  repsAdded,required TResult Function( CountingPaused value)  paused,required TResult Function( CountingResumed value)  resumed,required TResult Function( CountingEnded value)  ended,required TResult Function( CountingCountFixed value)  countFixed,required TResult Function( CountingEffortChosen value)  effortChosen,required TResult Function( CountingSaved value)  saved,required TResult Function( CountingDiscarded value)  discarded,}){
final _that = this;
switch (_that) {
case CountingOpened():
return opened(_that);case CountingPhoneTurned():
return phoneTurned(_that);case CountingTiltAccepted():
return tiltAccepted(_that);case CountingFrameSeen():
return frameSeen(_that);case CountingWatchReported():
return watchReported(_that);case CountingTicked():
return ticked(_that);case CountingMeasuredAgain():
return measuredAgain(_that);case CountingByHandChosen():
return byHandChosen(_that);case CountingRepsAdded():
return repsAdded(_that);case CountingPaused():
return paused(_that);case CountingResumed():
return resumed(_that);case CountingEnded():
return ended(_that);case CountingCountFixed():
return countFixed(_that);case CountingEffortChosen():
return effortChosen(_that);case CountingSaved():
return saved(_that);case CountingDiscarded():
return discarded(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CountingOpened value)?  opened,TResult? Function( CountingPhoneTurned value)?  phoneTurned,TResult? Function( CountingTiltAccepted value)?  tiltAccepted,TResult? Function( CountingFrameSeen value)?  frameSeen,TResult? Function( CountingWatchReported value)?  watchReported,TResult? Function( CountingTicked value)?  ticked,TResult? Function( CountingMeasuredAgain value)?  measuredAgain,TResult? Function( CountingByHandChosen value)?  byHandChosen,TResult? Function( CountingRepsAdded value)?  repsAdded,TResult? Function( CountingPaused value)?  paused,TResult? Function( CountingResumed value)?  resumed,TResult? Function( CountingEnded value)?  ended,TResult? Function( CountingCountFixed value)?  countFixed,TResult? Function( CountingEffortChosen value)?  effortChosen,TResult? Function( CountingSaved value)?  saved,TResult? Function( CountingDiscarded value)?  discarded,}){
final _that = this;
switch (_that) {
case CountingOpened() when opened != null:
return opened(_that);case CountingPhoneTurned() when phoneTurned != null:
return phoneTurned(_that);case CountingTiltAccepted() when tiltAccepted != null:
return tiltAccepted(_that);case CountingFrameSeen() when frameSeen != null:
return frameSeen(_that);case CountingWatchReported() when watchReported != null:
return watchReported(_that);case CountingTicked() when ticked != null:
return ticked(_that);case CountingMeasuredAgain() when measuredAgain != null:
return measuredAgain(_that);case CountingByHandChosen() when byHandChosen != null:
return byHandChosen(_that);case CountingRepsAdded() when repsAdded != null:
return repsAdded(_that);case CountingPaused() when paused != null:
return paused(_that);case CountingResumed() when resumed != null:
return resumed(_that);case CountingEnded() when ended != null:
return ended(_that);case CountingCountFixed() when countFixed != null:
return countFixed(_that);case CountingEffortChosen() when effortChosen != null:
return effortChosen(_that);case CountingSaved() when saved != null:
return saved(_that);case CountingDiscarded() when discarded != null:
return discarded(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  opened,TResult Function( bool isFlat)?  phoneTurned,TResult Function()?  tiltAccepted,TResult Function( FaceTrackingSnapshot frame)?  frameSeen,TResult Function( WatchStatus status)?  watchReported,TResult Function()?  ticked,TResult Function()?  measuredAgain,TResult Function()?  byHandChosen,TResult Function( int reps)?  repsAdded,TResult Function()?  paused,TResult Function()?  resumed,TResult Function()?  ended,TResult Function( int reps)?  countFixed,TResult Function( int effort)?  effortChosen,TResult Function( bool isHealthOn)?  saved,TResult Function()?  discarded,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CountingOpened() when opened != null:
return opened();case CountingPhoneTurned() when phoneTurned != null:
return phoneTurned(_that.isFlat);case CountingTiltAccepted() when tiltAccepted != null:
return tiltAccepted();case CountingFrameSeen() when frameSeen != null:
return frameSeen(_that.frame);case CountingWatchReported() when watchReported != null:
return watchReported(_that.status);case CountingTicked() when ticked != null:
return ticked();case CountingMeasuredAgain() when measuredAgain != null:
return measuredAgain();case CountingByHandChosen() when byHandChosen != null:
return byHandChosen();case CountingRepsAdded() when repsAdded != null:
return repsAdded(_that.reps);case CountingPaused() when paused != null:
return paused();case CountingResumed() when resumed != null:
return resumed();case CountingEnded() when ended != null:
return ended();case CountingCountFixed() when countFixed != null:
return countFixed(_that.reps);case CountingEffortChosen() when effortChosen != null:
return effortChosen(_that.effort);case CountingSaved() when saved != null:
return saved(_that.isHealthOn);case CountingDiscarded() when discarded != null:
return discarded();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  opened,required TResult Function( bool isFlat)  phoneTurned,required TResult Function()  tiltAccepted,required TResult Function( FaceTrackingSnapshot frame)  frameSeen,required TResult Function( WatchStatus status)  watchReported,required TResult Function()  ticked,required TResult Function()  measuredAgain,required TResult Function()  byHandChosen,required TResult Function( int reps)  repsAdded,required TResult Function()  paused,required TResult Function()  resumed,required TResult Function()  ended,required TResult Function( int reps)  countFixed,required TResult Function( int effort)  effortChosen,required TResult Function( bool isHealthOn)  saved,required TResult Function()  discarded,}) {final _that = this;
switch (_that) {
case CountingOpened():
return opened();case CountingPhoneTurned():
return phoneTurned(_that.isFlat);case CountingTiltAccepted():
return tiltAccepted();case CountingFrameSeen():
return frameSeen(_that.frame);case CountingWatchReported():
return watchReported(_that.status);case CountingTicked():
return ticked();case CountingMeasuredAgain():
return measuredAgain();case CountingByHandChosen():
return byHandChosen();case CountingRepsAdded():
return repsAdded(_that.reps);case CountingPaused():
return paused();case CountingResumed():
return resumed();case CountingEnded():
return ended();case CountingCountFixed():
return countFixed(_that.reps);case CountingEffortChosen():
return effortChosen(_that.effort);case CountingSaved():
return saved(_that.isHealthOn);case CountingDiscarded():
return discarded();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  opened,TResult? Function( bool isFlat)?  phoneTurned,TResult? Function()?  tiltAccepted,TResult? Function( FaceTrackingSnapshot frame)?  frameSeen,TResult? Function( WatchStatus status)?  watchReported,TResult? Function()?  ticked,TResult? Function()?  measuredAgain,TResult? Function()?  byHandChosen,TResult? Function( int reps)?  repsAdded,TResult? Function()?  paused,TResult? Function()?  resumed,TResult? Function()?  ended,TResult? Function( int reps)?  countFixed,TResult? Function( int effort)?  effortChosen,TResult? Function( bool isHealthOn)?  saved,TResult? Function()?  discarded,}) {final _that = this;
switch (_that) {
case CountingOpened() when opened != null:
return opened();case CountingPhoneTurned() when phoneTurned != null:
return phoneTurned(_that.isFlat);case CountingTiltAccepted() when tiltAccepted != null:
return tiltAccepted();case CountingFrameSeen() when frameSeen != null:
return frameSeen(_that.frame);case CountingWatchReported() when watchReported != null:
return watchReported(_that.status);case CountingTicked() when ticked != null:
return ticked();case CountingMeasuredAgain() when measuredAgain != null:
return measuredAgain();case CountingByHandChosen() when byHandChosen != null:
return byHandChosen();case CountingRepsAdded() when repsAdded != null:
return repsAdded(_that.reps);case CountingPaused() when paused != null:
return paused();case CountingResumed() when resumed != null:
return resumed();case CountingEnded() when ended != null:
return ended();case CountingCountFixed() when countFixed != null:
return countFixed(_that.reps);case CountingEffortChosen() when effortChosen != null:
return effortChosen(_that.effort);case CountingSaved() when saved != null:
return saved(_that.isHealthOn);case CountingDiscarded() when discarded != null:
return discarded();case _:
  return null;

}
}

}

/// @nodoc


class CountingOpened implements CountingEvent {
  const CountingOpened();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingOpened);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CountingEvent.opened()';
}


}




/// @nodoc


class CountingPhoneTurned implements CountingEvent {
  const CountingPhoneTurned({required this.isFlat});
  

 final  bool isFlat;

/// Create a copy of CountingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CountingPhoneTurnedCopyWith<CountingPhoneTurned> get copyWith => _$CountingPhoneTurnedCopyWithImpl<CountingPhoneTurned>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingPhoneTurned&&(identical(other.isFlat, isFlat) || other.isFlat == isFlat));
}


@override
int get hashCode => Object.hash(runtimeType,isFlat);

@override
String toString() {
  return 'CountingEvent.phoneTurned(isFlat: $isFlat)';
}


}

/// @nodoc
abstract mixin class $CountingPhoneTurnedCopyWith<$Res> implements $CountingEventCopyWith<$Res> {
  factory $CountingPhoneTurnedCopyWith(CountingPhoneTurned value, $Res Function(CountingPhoneTurned) _then) = _$CountingPhoneTurnedCopyWithImpl;
@useResult
$Res call({
 bool isFlat
});




}
/// @nodoc
class _$CountingPhoneTurnedCopyWithImpl<$Res>
    implements $CountingPhoneTurnedCopyWith<$Res> {
  _$CountingPhoneTurnedCopyWithImpl(this._self, this._then);

  final CountingPhoneTurned _self;
  final $Res Function(CountingPhoneTurned) _then;

/// Create a copy of CountingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? isFlat = null,}) {
  return _then(CountingPhoneTurned(
isFlat: null == isFlat ? _self.isFlat : isFlat // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class CountingTiltAccepted implements CountingEvent {
  const CountingTiltAccepted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingTiltAccepted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CountingEvent.tiltAccepted()';
}


}




/// @nodoc


class CountingFrameSeen implements CountingEvent {
  const CountingFrameSeen(this.frame);
  

 final  FaceTrackingSnapshot frame;

/// Create a copy of CountingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CountingFrameSeenCopyWith<CountingFrameSeen> get copyWith => _$CountingFrameSeenCopyWithImpl<CountingFrameSeen>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingFrameSeen&&(identical(other.frame, frame) || other.frame == frame));
}


@override
int get hashCode => Object.hash(runtimeType,frame);

@override
String toString() {
  return 'CountingEvent.frameSeen(frame: $frame)';
}


}

/// @nodoc
abstract mixin class $CountingFrameSeenCopyWith<$Res> implements $CountingEventCopyWith<$Res> {
  factory $CountingFrameSeenCopyWith(CountingFrameSeen value, $Res Function(CountingFrameSeen) _then) = _$CountingFrameSeenCopyWithImpl;
@useResult
$Res call({
 FaceTrackingSnapshot frame
});


$FaceTrackingSnapshotCopyWith<$Res> get frame;

}
/// @nodoc
class _$CountingFrameSeenCopyWithImpl<$Res>
    implements $CountingFrameSeenCopyWith<$Res> {
  _$CountingFrameSeenCopyWithImpl(this._self, this._then);

  final CountingFrameSeen _self;
  final $Res Function(CountingFrameSeen) _then;

/// Create a copy of CountingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? frame = null,}) {
  return _then(CountingFrameSeen(
null == frame ? _self.frame : frame // ignore: cast_nullable_to_non_nullable
as FaceTrackingSnapshot,
  ));
}

/// Create a copy of CountingEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FaceTrackingSnapshotCopyWith<$Res> get frame {
  
  return $FaceTrackingSnapshotCopyWith<$Res>(_self.frame, (value) {
    return _then(_self.copyWith(frame: value));
  });
}
}

/// @nodoc


class CountingWatchReported implements CountingEvent {
  const CountingWatchReported(this.status);
  

 final  WatchStatus status;

/// Create a copy of CountingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CountingWatchReportedCopyWith<CountingWatchReported> get copyWith => _$CountingWatchReportedCopyWithImpl<CountingWatchReported>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingWatchReported&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,status);

@override
String toString() {
  return 'CountingEvent.watchReported(status: $status)';
}


}

/// @nodoc
abstract mixin class $CountingWatchReportedCopyWith<$Res> implements $CountingEventCopyWith<$Res> {
  factory $CountingWatchReportedCopyWith(CountingWatchReported value, $Res Function(CountingWatchReported) _then) = _$CountingWatchReportedCopyWithImpl;
@useResult
$Res call({
 WatchStatus status
});




}
/// @nodoc
class _$CountingWatchReportedCopyWithImpl<$Res>
    implements $CountingWatchReportedCopyWith<$Res> {
  _$CountingWatchReportedCopyWithImpl(this._self, this._then);

  final CountingWatchReported _self;
  final $Res Function(CountingWatchReported) _then;

/// Create a copy of CountingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? status = null,}) {
  return _then(CountingWatchReported(
null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WatchStatus,
  ));
}


}

/// @nodoc


class CountingTicked implements CountingEvent {
  const CountingTicked();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingTicked);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CountingEvent.ticked()';
}


}




/// @nodoc


class CountingMeasuredAgain implements CountingEvent {
  const CountingMeasuredAgain();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingMeasuredAgain);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CountingEvent.measuredAgain()';
}


}




/// @nodoc


class CountingByHandChosen implements CountingEvent {
  const CountingByHandChosen();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingByHandChosen);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CountingEvent.byHandChosen()';
}


}




/// @nodoc


class CountingRepsAdded implements CountingEvent {
  const CountingRepsAdded(this.reps);
  

 final  int reps;

/// Create a copy of CountingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CountingRepsAddedCopyWith<CountingRepsAdded> get copyWith => _$CountingRepsAddedCopyWithImpl<CountingRepsAdded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingRepsAdded&&(identical(other.reps, reps) || other.reps == reps));
}


@override
int get hashCode => Object.hash(runtimeType,reps);

@override
String toString() {
  return 'CountingEvent.repsAdded(reps: $reps)';
}


}

/// @nodoc
abstract mixin class $CountingRepsAddedCopyWith<$Res> implements $CountingEventCopyWith<$Res> {
  factory $CountingRepsAddedCopyWith(CountingRepsAdded value, $Res Function(CountingRepsAdded) _then) = _$CountingRepsAddedCopyWithImpl;
@useResult
$Res call({
 int reps
});




}
/// @nodoc
class _$CountingRepsAddedCopyWithImpl<$Res>
    implements $CountingRepsAddedCopyWith<$Res> {
  _$CountingRepsAddedCopyWithImpl(this._self, this._then);

  final CountingRepsAdded _self;
  final $Res Function(CountingRepsAdded) _then;

/// Create a copy of CountingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reps = null,}) {
  return _then(CountingRepsAdded(
null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class CountingPaused implements CountingEvent {
  const CountingPaused();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingPaused);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CountingEvent.paused()';
}


}




/// @nodoc


class CountingResumed implements CountingEvent {
  const CountingResumed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingResumed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CountingEvent.resumed()';
}


}




/// @nodoc


class CountingEnded implements CountingEvent {
  const CountingEnded();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingEnded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CountingEvent.ended()';
}


}




/// @nodoc


class CountingCountFixed implements CountingEvent {
  const CountingCountFixed(this.reps);
  

 final  int reps;

/// Create a copy of CountingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CountingCountFixedCopyWith<CountingCountFixed> get copyWith => _$CountingCountFixedCopyWithImpl<CountingCountFixed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingCountFixed&&(identical(other.reps, reps) || other.reps == reps));
}


@override
int get hashCode => Object.hash(runtimeType,reps);

@override
String toString() {
  return 'CountingEvent.countFixed(reps: $reps)';
}


}

/// @nodoc
abstract mixin class $CountingCountFixedCopyWith<$Res> implements $CountingEventCopyWith<$Res> {
  factory $CountingCountFixedCopyWith(CountingCountFixed value, $Res Function(CountingCountFixed) _then) = _$CountingCountFixedCopyWithImpl;
@useResult
$Res call({
 int reps
});




}
/// @nodoc
class _$CountingCountFixedCopyWithImpl<$Res>
    implements $CountingCountFixedCopyWith<$Res> {
  _$CountingCountFixedCopyWithImpl(this._self, this._then);

  final CountingCountFixed _self;
  final $Res Function(CountingCountFixed) _then;

/// Create a copy of CountingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reps = null,}) {
  return _then(CountingCountFixed(
null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class CountingEffortChosen implements CountingEvent {
  const CountingEffortChosen(this.effort);
  

 final  int effort;

/// Create a copy of CountingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CountingEffortChosenCopyWith<CountingEffortChosen> get copyWith => _$CountingEffortChosenCopyWithImpl<CountingEffortChosen>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingEffortChosen&&(identical(other.effort, effort) || other.effort == effort));
}


@override
int get hashCode => Object.hash(runtimeType,effort);

@override
String toString() {
  return 'CountingEvent.effortChosen(effort: $effort)';
}


}

/// @nodoc
abstract mixin class $CountingEffortChosenCopyWith<$Res> implements $CountingEventCopyWith<$Res> {
  factory $CountingEffortChosenCopyWith(CountingEffortChosen value, $Res Function(CountingEffortChosen) _then) = _$CountingEffortChosenCopyWithImpl;
@useResult
$Res call({
 int effort
});




}
/// @nodoc
class _$CountingEffortChosenCopyWithImpl<$Res>
    implements $CountingEffortChosenCopyWith<$Res> {
  _$CountingEffortChosenCopyWithImpl(this._self, this._then);

  final CountingEffortChosen _self;
  final $Res Function(CountingEffortChosen) _then;

/// Create a copy of CountingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? effort = null,}) {
  return _then(CountingEffortChosen(
null == effort ? _self.effort : effort // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class CountingSaved implements CountingEvent {
  const CountingSaved({required this.isHealthOn});
  

 final  bool isHealthOn;

/// Create a copy of CountingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CountingSavedCopyWith<CountingSaved> get copyWith => _$CountingSavedCopyWithImpl<CountingSaved>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingSaved&&(identical(other.isHealthOn, isHealthOn) || other.isHealthOn == isHealthOn));
}


@override
int get hashCode => Object.hash(runtimeType,isHealthOn);

@override
String toString() {
  return 'CountingEvent.saved(isHealthOn: $isHealthOn)';
}


}

/// @nodoc
abstract mixin class $CountingSavedCopyWith<$Res> implements $CountingEventCopyWith<$Res> {
  factory $CountingSavedCopyWith(CountingSaved value, $Res Function(CountingSaved) _then) = _$CountingSavedCopyWithImpl;
@useResult
$Res call({
 bool isHealthOn
});




}
/// @nodoc
class _$CountingSavedCopyWithImpl<$Res>
    implements $CountingSavedCopyWith<$Res> {
  _$CountingSavedCopyWithImpl(this._self, this._then);

  final CountingSaved _self;
  final $Res Function(CountingSaved) _then;

/// Create a copy of CountingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? isHealthOn = null,}) {
  return _then(CountingSaved(
isHealthOn: null == isHealthOn ? _self.isHealthOn : isHealthOn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class CountingDiscarded implements CountingEvent {
  const CountingDiscarded();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingDiscarded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CountingEvent.discarded()';
}


}




/// @nodoc
mixin _$CountingState {

 CountingStep get step;/// False when the person counts, by tapping the screen.
 bool get isByCamera; CameraProblem? get problem;// Getting into position.
/// Whether the phone is lying on its back. Null on a phone that cannot
/// tell.
 bool? get isFlat; bool get hasFace; bool get isTooClose;/// How far round the ring has closed, 0 to 1.
 double get hold;// Counting.
 List<RepMark> get marks;/// How large the face is against its size at the top of a rep.
 double get closeness;/// Deep enough. The rep counts once they are back at the top.
 bool get isDown;/// The last thing that happened was a rep too shallow to count.
 bool get wasTooShallow;/// Nobody has been in front of the camera for a few seconds.
 bool get isFaceLost; bool get isPaused; Duration get elapsed; int? get heartRate; double? get calories;// Checking the set.
 int? get effort; DateTime? get endedAt;/// Done was pressed on the watch. It means the same as Save here.
 bool get isSaveAsked; bool get isSaving; bool get isHealthExportFailed;/// The health app took the set, from the watch or from the phone.
 bool get isInHealth; String? get sessionId;
/// Create a copy of CountingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CountingStateCopyWith<CountingState> get copyWith => _$CountingStateCopyWithImpl<CountingState>(this as CountingState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CountingState&&(identical(other.step, step) || other.step == step)&&(identical(other.isByCamera, isByCamera) || other.isByCamera == isByCamera)&&(identical(other.problem, problem) || other.problem == problem)&&(identical(other.isFlat, isFlat) || other.isFlat == isFlat)&&(identical(other.hasFace, hasFace) || other.hasFace == hasFace)&&(identical(other.isTooClose, isTooClose) || other.isTooClose == isTooClose)&&(identical(other.hold, hold) || other.hold == hold)&&const DeepCollectionEquality().equals(other.marks, marks)&&(identical(other.closeness, closeness) || other.closeness == closeness)&&(identical(other.isDown, isDown) || other.isDown == isDown)&&(identical(other.wasTooShallow, wasTooShallow) || other.wasTooShallow == wasTooShallow)&&(identical(other.isFaceLost, isFaceLost) || other.isFaceLost == isFaceLost)&&(identical(other.isPaused, isPaused) || other.isPaused == isPaused)&&(identical(other.elapsed, elapsed) || other.elapsed == elapsed)&&(identical(other.heartRate, heartRate) || other.heartRate == heartRate)&&(identical(other.calories, calories) || other.calories == calories)&&(identical(other.effort, effort) || other.effort == effort)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.isSaveAsked, isSaveAsked) || other.isSaveAsked == isSaveAsked)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving)&&(identical(other.isHealthExportFailed, isHealthExportFailed) || other.isHealthExportFailed == isHealthExportFailed)&&(identical(other.isInHealth, isInHealth) || other.isInHealth == isInHealth)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId));
}


@override
int get hashCode => Object.hashAll([runtimeType,step,isByCamera,problem,isFlat,hasFace,isTooClose,hold,const DeepCollectionEquality().hash(marks),closeness,isDown,wasTooShallow,isFaceLost,isPaused,elapsed,heartRate,calories,effort,endedAt,isSaveAsked,isSaving,isHealthExportFailed,isInHealth,sessionId]);

@override
String toString() {
  return 'CountingState(step: $step, isByCamera: $isByCamera, problem: $problem, isFlat: $isFlat, hasFace: $hasFace, isTooClose: $isTooClose, hold: $hold, marks: $marks, closeness: $closeness, isDown: $isDown, wasTooShallow: $wasTooShallow, isFaceLost: $isFaceLost, isPaused: $isPaused, elapsed: $elapsed, heartRate: $heartRate, calories: $calories, effort: $effort, endedAt: $endedAt, isSaveAsked: $isSaveAsked, isSaving: $isSaving, isHealthExportFailed: $isHealthExportFailed, isInHealth: $isInHealth, sessionId: $sessionId)';
}


}

/// @nodoc
abstract mixin class $CountingStateCopyWith<$Res>  {
  factory $CountingStateCopyWith(CountingState value, $Res Function(CountingState) _then) = _$CountingStateCopyWithImpl;
@useResult
$Res call({
 CountingStep step, bool isByCamera, CameraProblem? problem, bool? isFlat, bool hasFace, bool isTooClose, double hold, List<RepMark> marks, double closeness, bool isDown, bool wasTooShallow, bool isFaceLost, bool isPaused, Duration elapsed, int? heartRate, double? calories, int? effort, DateTime? endedAt, bool isSaveAsked, bool isSaving, bool isHealthExportFailed, bool isInHealth, String? sessionId
});




}
/// @nodoc
class _$CountingStateCopyWithImpl<$Res>
    implements $CountingStateCopyWith<$Res> {
  _$CountingStateCopyWithImpl(this._self, this._then);

  final CountingState _self;
  final $Res Function(CountingState) _then;

/// Create a copy of CountingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? step = null,Object? isByCamera = null,Object? problem = freezed,Object? isFlat = freezed,Object? hasFace = null,Object? isTooClose = null,Object? hold = null,Object? marks = null,Object? closeness = null,Object? isDown = null,Object? wasTooShallow = null,Object? isFaceLost = null,Object? isPaused = null,Object? elapsed = null,Object? heartRate = freezed,Object? calories = freezed,Object? effort = freezed,Object? endedAt = freezed,Object? isSaveAsked = null,Object? isSaving = null,Object? isHealthExportFailed = null,Object? isInHealth = null,Object? sessionId = freezed,}) {
  return _then(_self.copyWith(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as CountingStep,isByCamera: null == isByCamera ? _self.isByCamera : isByCamera // ignore: cast_nullable_to_non_nullable
as bool,problem: freezed == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as CameraProblem?,isFlat: freezed == isFlat ? _self.isFlat : isFlat // ignore: cast_nullable_to_non_nullable
as bool?,hasFace: null == hasFace ? _self.hasFace : hasFace // ignore: cast_nullable_to_non_nullable
as bool,isTooClose: null == isTooClose ? _self.isTooClose : isTooClose // ignore: cast_nullable_to_non_nullable
as bool,hold: null == hold ? _self.hold : hold // ignore: cast_nullable_to_non_nullable
as double,marks: null == marks ? _self.marks : marks // ignore: cast_nullable_to_non_nullable
as List<RepMark>,closeness: null == closeness ? _self.closeness : closeness // ignore: cast_nullable_to_non_nullable
as double,isDown: null == isDown ? _self.isDown : isDown // ignore: cast_nullable_to_non_nullable
as bool,wasTooShallow: null == wasTooShallow ? _self.wasTooShallow : wasTooShallow // ignore: cast_nullable_to_non_nullable
as bool,isFaceLost: null == isFaceLost ? _self.isFaceLost : isFaceLost // ignore: cast_nullable_to_non_nullable
as bool,isPaused: null == isPaused ? _self.isPaused : isPaused // ignore: cast_nullable_to_non_nullable
as bool,elapsed: null == elapsed ? _self.elapsed : elapsed // ignore: cast_nullable_to_non_nullable
as Duration,heartRate: freezed == heartRate ? _self.heartRate : heartRate // ignore: cast_nullable_to_non_nullable
as int?,calories: freezed == calories ? _self.calories : calories // ignore: cast_nullable_to_non_nullable
as double?,effort: freezed == effort ? _self.effort : effort // ignore: cast_nullable_to_non_nullable
as int?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isSaveAsked: null == isSaveAsked ? _self.isSaveAsked : isSaveAsked // ignore: cast_nullable_to_non_nullable
as bool,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,isHealthExportFailed: null == isHealthExportFailed ? _self.isHealthExportFailed : isHealthExportFailed // ignore: cast_nullable_to_non_nullable
as bool,isInHealth: null == isInHealth ? _self.isInHealth : isInHealth // ignore: cast_nullable_to_non_nullable
as bool,sessionId: freezed == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CountingState].
extension CountingStatePatterns on CountingState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CountingState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CountingState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CountingState value)  $default,){
final _that = this;
switch (_that) {
case _CountingState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CountingState value)?  $default,){
final _that = this;
switch (_that) {
case _CountingState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CountingStep step,  bool isByCamera,  CameraProblem? problem,  bool? isFlat,  bool hasFace,  bool isTooClose,  double hold,  List<RepMark> marks,  double closeness,  bool isDown,  bool wasTooShallow,  bool isFaceLost,  bool isPaused,  Duration elapsed,  int? heartRate,  double? calories,  int? effort,  DateTime? endedAt,  bool isSaveAsked,  bool isSaving,  bool isHealthExportFailed,  bool isInHealth,  String? sessionId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CountingState() when $default != null:
return $default(_that.step,_that.isByCamera,_that.problem,_that.isFlat,_that.hasFace,_that.isTooClose,_that.hold,_that.marks,_that.closeness,_that.isDown,_that.wasTooShallow,_that.isFaceLost,_that.isPaused,_that.elapsed,_that.heartRate,_that.calories,_that.effort,_that.endedAt,_that.isSaveAsked,_that.isSaving,_that.isHealthExportFailed,_that.isInHealth,_that.sessionId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CountingStep step,  bool isByCamera,  CameraProblem? problem,  bool? isFlat,  bool hasFace,  bool isTooClose,  double hold,  List<RepMark> marks,  double closeness,  bool isDown,  bool wasTooShallow,  bool isFaceLost,  bool isPaused,  Duration elapsed,  int? heartRate,  double? calories,  int? effort,  DateTime? endedAt,  bool isSaveAsked,  bool isSaving,  bool isHealthExportFailed,  bool isInHealth,  String? sessionId)  $default,) {final _that = this;
switch (_that) {
case _CountingState():
return $default(_that.step,_that.isByCamera,_that.problem,_that.isFlat,_that.hasFace,_that.isTooClose,_that.hold,_that.marks,_that.closeness,_that.isDown,_that.wasTooShallow,_that.isFaceLost,_that.isPaused,_that.elapsed,_that.heartRate,_that.calories,_that.effort,_that.endedAt,_that.isSaveAsked,_that.isSaving,_that.isHealthExportFailed,_that.isInHealth,_that.sessionId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CountingStep step,  bool isByCamera,  CameraProblem? problem,  bool? isFlat,  bool hasFace,  bool isTooClose,  double hold,  List<RepMark> marks,  double closeness,  bool isDown,  bool wasTooShallow,  bool isFaceLost,  bool isPaused,  Duration elapsed,  int? heartRate,  double? calories,  int? effort,  DateTime? endedAt,  bool isSaveAsked,  bool isSaving,  bool isHealthExportFailed,  bool isInHealth,  String? sessionId)?  $default,) {final _that = this;
switch (_that) {
case _CountingState() when $default != null:
return $default(_that.step,_that.isByCamera,_that.problem,_that.isFlat,_that.hasFace,_that.isTooClose,_that.hold,_that.marks,_that.closeness,_that.isDown,_that.wasTooShallow,_that.isFaceLost,_that.isPaused,_that.elapsed,_that.heartRate,_that.calories,_that.effort,_that.endedAt,_that.isSaveAsked,_that.isSaving,_that.isHealthExportFailed,_that.isInHealth,_that.sessionId);case _:
  return null;

}
}

}

/// @nodoc


class _CountingState extends CountingState {
  const _CountingState({this.step = CountingStep.opening, this.isByCamera = true, this.problem, this.isFlat, this.hasFace = false, this.isTooClose = false, this.hold = 0.0, final  List<RepMark> marks = const <RepMark>[], this.closeness = 1.0, this.isDown = false, this.wasTooShallow = false, this.isFaceLost = false, this.isPaused = false, this.elapsed = Duration.zero, this.heartRate, this.calories, this.effort, this.endedAt, this.isSaveAsked = false, this.isSaving = false, this.isHealthExportFailed = false, this.isInHealth = false, this.sessionId}): _marks = marks,super._();
  

@override@JsonKey() final  CountingStep step;
/// False when the person counts, by tapping the screen.
@override@JsonKey() final  bool isByCamera;
@override final  CameraProblem? problem;
// Getting into position.
/// Whether the phone is lying on its back. Null on a phone that cannot
/// tell.
@override final  bool? isFlat;
@override@JsonKey() final  bool hasFace;
@override@JsonKey() final  bool isTooClose;
/// How far round the ring has closed, 0 to 1.
@override@JsonKey() final  double hold;
// Counting.
 final  List<RepMark> _marks;
// Counting.
@override@JsonKey() List<RepMark> get marks {
  if (_marks is EqualUnmodifiableListView) return _marks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_marks);
}

/// How large the face is against its size at the top of a rep.
@override@JsonKey() final  double closeness;
/// Deep enough. The rep counts once they are back at the top.
@override@JsonKey() final  bool isDown;
/// The last thing that happened was a rep too shallow to count.
@override@JsonKey() final  bool wasTooShallow;
/// Nobody has been in front of the camera for a few seconds.
@override@JsonKey() final  bool isFaceLost;
@override@JsonKey() final  bool isPaused;
@override@JsonKey() final  Duration elapsed;
@override final  int? heartRate;
@override final  double? calories;
// Checking the set.
@override final  int? effort;
@override final  DateTime? endedAt;
/// Done was pressed on the watch. It means the same as Save here.
@override@JsonKey() final  bool isSaveAsked;
@override@JsonKey() final  bool isSaving;
@override@JsonKey() final  bool isHealthExportFailed;
/// The health app took the set, from the watch or from the phone.
@override@JsonKey() final  bool isInHealth;
@override final  String? sessionId;

/// Create a copy of CountingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CountingStateCopyWith<_CountingState> get copyWith => __$CountingStateCopyWithImpl<_CountingState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CountingState&&(identical(other.step, step) || other.step == step)&&(identical(other.isByCamera, isByCamera) || other.isByCamera == isByCamera)&&(identical(other.problem, problem) || other.problem == problem)&&(identical(other.isFlat, isFlat) || other.isFlat == isFlat)&&(identical(other.hasFace, hasFace) || other.hasFace == hasFace)&&(identical(other.isTooClose, isTooClose) || other.isTooClose == isTooClose)&&(identical(other.hold, hold) || other.hold == hold)&&const DeepCollectionEquality().equals(other._marks, _marks)&&(identical(other.closeness, closeness) || other.closeness == closeness)&&(identical(other.isDown, isDown) || other.isDown == isDown)&&(identical(other.wasTooShallow, wasTooShallow) || other.wasTooShallow == wasTooShallow)&&(identical(other.isFaceLost, isFaceLost) || other.isFaceLost == isFaceLost)&&(identical(other.isPaused, isPaused) || other.isPaused == isPaused)&&(identical(other.elapsed, elapsed) || other.elapsed == elapsed)&&(identical(other.heartRate, heartRate) || other.heartRate == heartRate)&&(identical(other.calories, calories) || other.calories == calories)&&(identical(other.effort, effort) || other.effort == effort)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.isSaveAsked, isSaveAsked) || other.isSaveAsked == isSaveAsked)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving)&&(identical(other.isHealthExportFailed, isHealthExportFailed) || other.isHealthExportFailed == isHealthExportFailed)&&(identical(other.isInHealth, isInHealth) || other.isInHealth == isInHealth)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId));
}


@override
int get hashCode => Object.hashAll([runtimeType,step,isByCamera,problem,isFlat,hasFace,isTooClose,hold,const DeepCollectionEquality().hash(_marks),closeness,isDown,wasTooShallow,isFaceLost,isPaused,elapsed,heartRate,calories,effort,endedAt,isSaveAsked,isSaving,isHealthExportFailed,isInHealth,sessionId]);

@override
String toString() {
  return 'CountingState(step: $step, isByCamera: $isByCamera, problem: $problem, isFlat: $isFlat, hasFace: $hasFace, isTooClose: $isTooClose, hold: $hold, marks: $marks, closeness: $closeness, isDown: $isDown, wasTooShallow: $wasTooShallow, isFaceLost: $isFaceLost, isPaused: $isPaused, elapsed: $elapsed, heartRate: $heartRate, calories: $calories, effort: $effort, endedAt: $endedAt, isSaveAsked: $isSaveAsked, isSaving: $isSaving, isHealthExportFailed: $isHealthExportFailed, isInHealth: $isInHealth, sessionId: $sessionId)';
}


}

/// @nodoc
abstract mixin class _$CountingStateCopyWith<$Res> implements $CountingStateCopyWith<$Res> {
  factory _$CountingStateCopyWith(_CountingState value, $Res Function(_CountingState) _then) = __$CountingStateCopyWithImpl;
@override @useResult
$Res call({
 CountingStep step, bool isByCamera, CameraProblem? problem, bool? isFlat, bool hasFace, bool isTooClose, double hold, List<RepMark> marks, double closeness, bool isDown, bool wasTooShallow, bool isFaceLost, bool isPaused, Duration elapsed, int? heartRate, double? calories, int? effort, DateTime? endedAt, bool isSaveAsked, bool isSaving, bool isHealthExportFailed, bool isInHealth, String? sessionId
});




}
/// @nodoc
class __$CountingStateCopyWithImpl<$Res>
    implements _$CountingStateCopyWith<$Res> {
  __$CountingStateCopyWithImpl(this._self, this._then);

  final _CountingState _self;
  final $Res Function(_CountingState) _then;

/// Create a copy of CountingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? step = null,Object? isByCamera = null,Object? problem = freezed,Object? isFlat = freezed,Object? hasFace = null,Object? isTooClose = null,Object? hold = null,Object? marks = null,Object? closeness = null,Object? isDown = null,Object? wasTooShallow = null,Object? isFaceLost = null,Object? isPaused = null,Object? elapsed = null,Object? heartRate = freezed,Object? calories = freezed,Object? effort = freezed,Object? endedAt = freezed,Object? isSaveAsked = null,Object? isSaving = null,Object? isHealthExportFailed = null,Object? isInHealth = null,Object? sessionId = freezed,}) {
  return _then(_CountingState(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as CountingStep,isByCamera: null == isByCamera ? _self.isByCamera : isByCamera // ignore: cast_nullable_to_non_nullable
as bool,problem: freezed == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as CameraProblem?,isFlat: freezed == isFlat ? _self.isFlat : isFlat // ignore: cast_nullable_to_non_nullable
as bool?,hasFace: null == hasFace ? _self.hasFace : hasFace // ignore: cast_nullable_to_non_nullable
as bool,isTooClose: null == isTooClose ? _self.isTooClose : isTooClose // ignore: cast_nullable_to_non_nullable
as bool,hold: null == hold ? _self.hold : hold // ignore: cast_nullable_to_non_nullable
as double,marks: null == marks ? _self._marks : marks // ignore: cast_nullable_to_non_nullable
as List<RepMark>,closeness: null == closeness ? _self.closeness : closeness // ignore: cast_nullable_to_non_nullable
as double,isDown: null == isDown ? _self.isDown : isDown // ignore: cast_nullable_to_non_nullable
as bool,wasTooShallow: null == wasTooShallow ? _self.wasTooShallow : wasTooShallow // ignore: cast_nullable_to_non_nullable
as bool,isFaceLost: null == isFaceLost ? _self.isFaceLost : isFaceLost // ignore: cast_nullable_to_non_nullable
as bool,isPaused: null == isPaused ? _self.isPaused : isPaused // ignore: cast_nullable_to_non_nullable
as bool,elapsed: null == elapsed ? _self.elapsed : elapsed // ignore: cast_nullable_to_non_nullable
as Duration,heartRate: freezed == heartRate ? _self.heartRate : heartRate // ignore: cast_nullable_to_non_nullable
as int?,calories: freezed == calories ? _self.calories : calories // ignore: cast_nullable_to_non_nullable
as double?,effort: freezed == effort ? _self.effort : effort // ignore: cast_nullable_to_non_nullable
as int?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isSaveAsked: null == isSaveAsked ? _self.isSaveAsked : isSaveAsked // ignore: cast_nullable_to_non_nullable
as bool,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,isHealthExportFailed: null == isHealthExportFailed ? _self.isHealthExportFailed : isHealthExportFailed // ignore: cast_nullable_to_non_nullable
as bool,isInHealth: null == isInHealth ? _self.isInHealth : isInHealth // ignore: cast_nullable_to_non_nullable
as bool,sessionId: freezed == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
