// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WorkoutEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'WorkoutEvent()';
}


}

/// @nodoc
class $WorkoutEventCopyWith<$Res>  {
$WorkoutEventCopyWith(WorkoutEvent _, $Res Function(WorkoutEvent) __);
}


/// Adds pattern-matching-related methods to [WorkoutEvent].
extension WorkoutEventPatterns on WorkoutEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LoadWorkoutDataEvent value)?  load,TResult Function( AddManualRepsEvent value)?  addManualReps,TResult Function( UndoLastEntryEvent value)?  undoLastEntry,TResult Function( SaveLiveSessionEvent value)?  saveLiveSession,TResult Function( BringInSessionsEvent value)?  bringInSessions,TResult Function( DeleteSessionEvent value)?  deleteSession,TResult Function( UpdateSessionRepsEvent value)?  updateSessionReps,TResult Function( MarkSessionInHealthEvent value)?  markSessionInHealth,TResult Function( UpdatePreferencesEvent value)?  updatePreferences,TResult Function( SyncWorkoutDataEvent value)?  sync,TResult Function( ResetWorkoutDataEvent value)?  reset,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LoadWorkoutDataEvent() when load != null:
return load(_that);case AddManualRepsEvent() when addManualReps != null:
return addManualReps(_that);case UndoLastEntryEvent() when undoLastEntry != null:
return undoLastEntry(_that);case SaveLiveSessionEvent() when saveLiveSession != null:
return saveLiveSession(_that);case BringInSessionsEvent() when bringInSessions != null:
return bringInSessions(_that);case DeleteSessionEvent() when deleteSession != null:
return deleteSession(_that);case UpdateSessionRepsEvent() when updateSessionReps != null:
return updateSessionReps(_that);case MarkSessionInHealthEvent() when markSessionInHealth != null:
return markSessionInHealth(_that);case UpdatePreferencesEvent() when updatePreferences != null:
return updatePreferences(_that);case SyncWorkoutDataEvent() when sync != null:
return sync(_that);case ResetWorkoutDataEvent() when reset != null:
return reset(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LoadWorkoutDataEvent value)  load,required TResult Function( AddManualRepsEvent value)  addManualReps,required TResult Function( UndoLastEntryEvent value)  undoLastEntry,required TResult Function( SaveLiveSessionEvent value)  saveLiveSession,required TResult Function( BringInSessionsEvent value)  bringInSessions,required TResult Function( DeleteSessionEvent value)  deleteSession,required TResult Function( UpdateSessionRepsEvent value)  updateSessionReps,required TResult Function( MarkSessionInHealthEvent value)  markSessionInHealth,required TResult Function( UpdatePreferencesEvent value)  updatePreferences,required TResult Function( SyncWorkoutDataEvent value)  sync,required TResult Function( ResetWorkoutDataEvent value)  reset,}){
final _that = this;
switch (_that) {
case LoadWorkoutDataEvent():
return load(_that);case AddManualRepsEvent():
return addManualReps(_that);case UndoLastEntryEvent():
return undoLastEntry(_that);case SaveLiveSessionEvent():
return saveLiveSession(_that);case BringInSessionsEvent():
return bringInSessions(_that);case DeleteSessionEvent():
return deleteSession(_that);case UpdateSessionRepsEvent():
return updateSessionReps(_that);case MarkSessionInHealthEvent():
return markSessionInHealth(_that);case UpdatePreferencesEvent():
return updatePreferences(_that);case SyncWorkoutDataEvent():
return sync(_that);case ResetWorkoutDataEvent():
return reset(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LoadWorkoutDataEvent value)?  load,TResult? Function( AddManualRepsEvent value)?  addManualReps,TResult? Function( UndoLastEntryEvent value)?  undoLastEntry,TResult? Function( SaveLiveSessionEvent value)?  saveLiveSession,TResult? Function( BringInSessionsEvent value)?  bringInSessions,TResult? Function( DeleteSessionEvent value)?  deleteSession,TResult? Function( UpdateSessionRepsEvent value)?  updateSessionReps,TResult? Function( MarkSessionInHealthEvent value)?  markSessionInHealth,TResult? Function( UpdatePreferencesEvent value)?  updatePreferences,TResult? Function( SyncWorkoutDataEvent value)?  sync,TResult? Function( ResetWorkoutDataEvent value)?  reset,}){
final _that = this;
switch (_that) {
case LoadWorkoutDataEvent() when load != null:
return load(_that);case AddManualRepsEvent() when addManualReps != null:
return addManualReps(_that);case UndoLastEntryEvent() when undoLastEntry != null:
return undoLastEntry(_that);case SaveLiveSessionEvent() when saveLiveSession != null:
return saveLiveSession(_that);case BringInSessionsEvent() when bringInSessions != null:
return bringInSessions(_that);case DeleteSessionEvent() when deleteSession != null:
return deleteSession(_that);case UpdateSessionRepsEvent() when updateSessionReps != null:
return updateSessionReps(_that);case MarkSessionInHealthEvent() when markSessionInHealth != null:
return markSessionInHealth(_that);case UpdatePreferencesEvent() when updatePreferences != null:
return updatePreferences(_that);case SyncWorkoutDataEvent() when sync != null:
return sync(_that);case ResetWorkoutDataEvent() when reset != null:
return reset(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function( int reps)?  addManualReps,TResult Function()?  undoLastEntry,TResult Function( int reps,  Duration duration,  String? sessionId,  Duration? avgRepDuration,  int manualAdjustments,  int? effortScore,  double? latestHeartRate,  double? activeCalories,  DateTime? endedAt,  List<RepMark> repMarks)?  saveLiveSession,TResult Function( List<WorkoutSession> sessions)?  bringInSessions,TResult Function( String sessionId)?  deleteSession,TResult Function( String sessionId,  int reps)?  updateSessionReps,TResult Function( String sessionId)?  markSessionInHealth,TResult Function( WorkoutPreferences preferences)?  updatePreferences,TResult Function()?  sync,TResult Function()?  reset,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LoadWorkoutDataEvent() when load != null:
return load();case AddManualRepsEvent() when addManualReps != null:
return addManualReps(_that.reps);case UndoLastEntryEvent() when undoLastEntry != null:
return undoLastEntry();case SaveLiveSessionEvent() when saveLiveSession != null:
return saveLiveSession(_that.reps,_that.duration,_that.sessionId,_that.avgRepDuration,_that.manualAdjustments,_that.effortScore,_that.latestHeartRate,_that.activeCalories,_that.endedAt,_that.repMarks);case BringInSessionsEvent() when bringInSessions != null:
return bringInSessions(_that.sessions);case DeleteSessionEvent() when deleteSession != null:
return deleteSession(_that.sessionId);case UpdateSessionRepsEvent() when updateSessionReps != null:
return updateSessionReps(_that.sessionId,_that.reps);case MarkSessionInHealthEvent() when markSessionInHealth != null:
return markSessionInHealth(_that.sessionId);case UpdatePreferencesEvent() when updatePreferences != null:
return updatePreferences(_that.preferences);case SyncWorkoutDataEvent() when sync != null:
return sync();case ResetWorkoutDataEvent() when reset != null:
return reset();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function( int reps)  addManualReps,required TResult Function()  undoLastEntry,required TResult Function( int reps,  Duration duration,  String? sessionId,  Duration? avgRepDuration,  int manualAdjustments,  int? effortScore,  double? latestHeartRate,  double? activeCalories,  DateTime? endedAt,  List<RepMark> repMarks)  saveLiveSession,required TResult Function( List<WorkoutSession> sessions)  bringInSessions,required TResult Function( String sessionId)  deleteSession,required TResult Function( String sessionId,  int reps)  updateSessionReps,required TResult Function( String sessionId)  markSessionInHealth,required TResult Function( WorkoutPreferences preferences)  updatePreferences,required TResult Function()  sync,required TResult Function()  reset,}) {final _that = this;
switch (_that) {
case LoadWorkoutDataEvent():
return load();case AddManualRepsEvent():
return addManualReps(_that.reps);case UndoLastEntryEvent():
return undoLastEntry();case SaveLiveSessionEvent():
return saveLiveSession(_that.reps,_that.duration,_that.sessionId,_that.avgRepDuration,_that.manualAdjustments,_that.effortScore,_that.latestHeartRate,_that.activeCalories,_that.endedAt,_that.repMarks);case BringInSessionsEvent():
return bringInSessions(_that.sessions);case DeleteSessionEvent():
return deleteSession(_that.sessionId);case UpdateSessionRepsEvent():
return updateSessionReps(_that.sessionId,_that.reps);case MarkSessionInHealthEvent():
return markSessionInHealth(_that.sessionId);case UpdatePreferencesEvent():
return updatePreferences(_that.preferences);case SyncWorkoutDataEvent():
return sync();case ResetWorkoutDataEvent():
return reset();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function( int reps)?  addManualReps,TResult? Function()?  undoLastEntry,TResult? Function( int reps,  Duration duration,  String? sessionId,  Duration? avgRepDuration,  int manualAdjustments,  int? effortScore,  double? latestHeartRate,  double? activeCalories,  DateTime? endedAt,  List<RepMark> repMarks)?  saveLiveSession,TResult? Function( List<WorkoutSession> sessions)?  bringInSessions,TResult? Function( String sessionId)?  deleteSession,TResult? Function( String sessionId,  int reps)?  updateSessionReps,TResult? Function( String sessionId)?  markSessionInHealth,TResult? Function( WorkoutPreferences preferences)?  updatePreferences,TResult? Function()?  sync,TResult? Function()?  reset,}) {final _that = this;
switch (_that) {
case LoadWorkoutDataEvent() when load != null:
return load();case AddManualRepsEvent() when addManualReps != null:
return addManualReps(_that.reps);case UndoLastEntryEvent() when undoLastEntry != null:
return undoLastEntry();case SaveLiveSessionEvent() when saveLiveSession != null:
return saveLiveSession(_that.reps,_that.duration,_that.sessionId,_that.avgRepDuration,_that.manualAdjustments,_that.effortScore,_that.latestHeartRate,_that.activeCalories,_that.endedAt,_that.repMarks);case BringInSessionsEvent() when bringInSessions != null:
return bringInSessions(_that.sessions);case DeleteSessionEvent() when deleteSession != null:
return deleteSession(_that.sessionId);case UpdateSessionRepsEvent() when updateSessionReps != null:
return updateSessionReps(_that.sessionId,_that.reps);case MarkSessionInHealthEvent() when markSessionInHealth != null:
return markSessionInHealth(_that.sessionId);case UpdatePreferencesEvent() when updatePreferences != null:
return updatePreferences(_that.preferences);case SyncWorkoutDataEvent() when sync != null:
return sync();case ResetWorkoutDataEvent() when reset != null:
return reset();case _:
  return null;

}
}

}

/// @nodoc


class LoadWorkoutDataEvent implements WorkoutEvent {
  const LoadWorkoutDataEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadWorkoutDataEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'WorkoutEvent.load()';
}


}




/// @nodoc


class AddManualRepsEvent implements WorkoutEvent {
  const AddManualRepsEvent(this.reps);
  

 final  int reps;

/// Create a copy of WorkoutEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddManualRepsEventCopyWith<AddManualRepsEvent> get copyWith => _$AddManualRepsEventCopyWithImpl<AddManualRepsEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddManualRepsEvent&&(identical(other.reps, reps) || other.reps == reps));
}


@override
int get hashCode => Object.hash(runtimeType,reps);

@override
String toString() {
  return 'WorkoutEvent.addManualReps(reps: $reps)';
}


}

/// @nodoc
abstract mixin class $AddManualRepsEventCopyWith<$Res> implements $WorkoutEventCopyWith<$Res> {
  factory $AddManualRepsEventCopyWith(AddManualRepsEvent value, $Res Function(AddManualRepsEvent) _then) = _$AddManualRepsEventCopyWithImpl;
@useResult
$Res call({
 int reps
});




}
/// @nodoc
class _$AddManualRepsEventCopyWithImpl<$Res>
    implements $AddManualRepsEventCopyWith<$Res> {
  _$AddManualRepsEventCopyWithImpl(this._self, this._then);

  final AddManualRepsEvent _self;
  final $Res Function(AddManualRepsEvent) _then;

/// Create a copy of WorkoutEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reps = null,}) {
  return _then(AddManualRepsEvent(
null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class UndoLastEntryEvent implements WorkoutEvent {
  const UndoLastEntryEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UndoLastEntryEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'WorkoutEvent.undoLastEntry()';
}


}




/// @nodoc


class SaveLiveSessionEvent implements WorkoutEvent {
  const SaveLiveSessionEvent({required this.reps, required this.duration, this.sessionId, this.avgRepDuration, this.manualAdjustments = 0, this.effortScore, this.latestHeartRate, this.activeCalories, this.endedAt, final  List<RepMark> repMarks = const []}): _repMarks = repMarks;
  

 final  int reps;
 final  Duration duration;
 final  String? sessionId;
 final  Duration? avgRepDuration;
@JsonKey() final  int manualAdjustments;
 final  int? effortScore;
 final  double? latestHeartRate;
 final  double? activeCalories;
/// When the set was done, which can be a while before it is saved.
 final  DateTime? endedAt;
/// How deep each rep went, in the order they were done.
 final  List<RepMark> _repMarks;
/// How deep each rep went, in the order they were done.
@JsonKey() List<RepMark> get repMarks {
  if (_repMarks is EqualUnmodifiableListView) return _repMarks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_repMarks);
}


/// Create a copy of WorkoutEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SaveLiveSessionEventCopyWith<SaveLiveSessionEvent> get copyWith => _$SaveLiveSessionEventCopyWithImpl<SaveLiveSessionEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SaveLiveSessionEvent&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.avgRepDuration, avgRepDuration) || other.avgRepDuration == avgRepDuration)&&(identical(other.manualAdjustments, manualAdjustments) || other.manualAdjustments == manualAdjustments)&&(identical(other.effortScore, effortScore) || other.effortScore == effortScore)&&(identical(other.latestHeartRate, latestHeartRate) || other.latestHeartRate == latestHeartRate)&&(identical(other.activeCalories, activeCalories) || other.activeCalories == activeCalories)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&const DeepCollectionEquality().equals(other._repMarks, _repMarks));
}


@override
int get hashCode => Object.hash(runtimeType,reps,duration,sessionId,avgRepDuration,manualAdjustments,effortScore,latestHeartRate,activeCalories,endedAt,const DeepCollectionEquality().hash(_repMarks));

@override
String toString() {
  return 'WorkoutEvent.saveLiveSession(reps: $reps, duration: $duration, sessionId: $sessionId, avgRepDuration: $avgRepDuration, manualAdjustments: $manualAdjustments, effortScore: $effortScore, latestHeartRate: $latestHeartRate, activeCalories: $activeCalories, endedAt: $endedAt, repMarks: $repMarks)';
}


}

/// @nodoc
abstract mixin class $SaveLiveSessionEventCopyWith<$Res> implements $WorkoutEventCopyWith<$Res> {
  factory $SaveLiveSessionEventCopyWith(SaveLiveSessionEvent value, $Res Function(SaveLiveSessionEvent) _then) = _$SaveLiveSessionEventCopyWithImpl;
@useResult
$Res call({
 int reps, Duration duration, String? sessionId, Duration? avgRepDuration, int manualAdjustments, int? effortScore, double? latestHeartRate, double? activeCalories, DateTime? endedAt, List<RepMark> repMarks
});




}
/// @nodoc
class _$SaveLiveSessionEventCopyWithImpl<$Res>
    implements $SaveLiveSessionEventCopyWith<$Res> {
  _$SaveLiveSessionEventCopyWithImpl(this._self, this._then);

  final SaveLiveSessionEvent _self;
  final $Res Function(SaveLiveSessionEvent) _then;

/// Create a copy of WorkoutEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reps = null,Object? duration = null,Object? sessionId = freezed,Object? avgRepDuration = freezed,Object? manualAdjustments = null,Object? effortScore = freezed,Object? latestHeartRate = freezed,Object? activeCalories = freezed,Object? endedAt = freezed,Object? repMarks = null,}) {
  return _then(SaveLiveSessionEvent(
reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,sessionId: freezed == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String?,avgRepDuration: freezed == avgRepDuration ? _self.avgRepDuration : avgRepDuration // ignore: cast_nullable_to_non_nullable
as Duration?,manualAdjustments: null == manualAdjustments ? _self.manualAdjustments : manualAdjustments // ignore: cast_nullable_to_non_nullable
as int,effortScore: freezed == effortScore ? _self.effortScore : effortScore // ignore: cast_nullable_to_non_nullable
as int?,latestHeartRate: freezed == latestHeartRate ? _self.latestHeartRate : latestHeartRate // ignore: cast_nullable_to_non_nullable
as double?,activeCalories: freezed == activeCalories ? _self.activeCalories : activeCalories // ignore: cast_nullable_to_non_nullable
as double?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,repMarks: null == repMarks ? _self._repMarks : repMarks // ignore: cast_nullable_to_non_nullable
as List<RepMark>,
  ));
}


}

/// @nodoc


class BringInSessionsEvent implements WorkoutEvent {
  const BringInSessionsEvent(final  List<WorkoutSession> sessions): _sessions = sessions;
  

 final  List<WorkoutSession> _sessions;
 List<WorkoutSession> get sessions {
  if (_sessions is EqualUnmodifiableListView) return _sessions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sessions);
}


/// Create a copy of WorkoutEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BringInSessionsEventCopyWith<BringInSessionsEvent> get copyWith => _$BringInSessionsEventCopyWithImpl<BringInSessionsEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BringInSessionsEvent&&const DeepCollectionEquality().equals(other._sessions, _sessions));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_sessions));

@override
String toString() {
  return 'WorkoutEvent.bringInSessions(sessions: $sessions)';
}


}

/// @nodoc
abstract mixin class $BringInSessionsEventCopyWith<$Res> implements $WorkoutEventCopyWith<$Res> {
  factory $BringInSessionsEventCopyWith(BringInSessionsEvent value, $Res Function(BringInSessionsEvent) _then) = _$BringInSessionsEventCopyWithImpl;
@useResult
$Res call({
 List<WorkoutSession> sessions
});




}
/// @nodoc
class _$BringInSessionsEventCopyWithImpl<$Res>
    implements $BringInSessionsEventCopyWith<$Res> {
  _$BringInSessionsEventCopyWithImpl(this._self, this._then);

  final BringInSessionsEvent _self;
  final $Res Function(BringInSessionsEvent) _then;

/// Create a copy of WorkoutEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sessions = null,}) {
  return _then(BringInSessionsEvent(
null == sessions ? _self._sessions : sessions // ignore: cast_nullable_to_non_nullable
as List<WorkoutSession>,
  ));
}


}

/// @nodoc


class DeleteSessionEvent implements WorkoutEvent {
  const DeleteSessionEvent(this.sessionId);
  

 final  String sessionId;

/// Create a copy of WorkoutEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteSessionEventCopyWith<DeleteSessionEvent> get copyWith => _$DeleteSessionEventCopyWithImpl<DeleteSessionEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteSessionEvent&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId));
}


@override
int get hashCode => Object.hash(runtimeType,sessionId);

@override
String toString() {
  return 'WorkoutEvent.deleteSession(sessionId: $sessionId)';
}


}

/// @nodoc
abstract mixin class $DeleteSessionEventCopyWith<$Res> implements $WorkoutEventCopyWith<$Res> {
  factory $DeleteSessionEventCopyWith(DeleteSessionEvent value, $Res Function(DeleteSessionEvent) _then) = _$DeleteSessionEventCopyWithImpl;
@useResult
$Res call({
 String sessionId
});




}
/// @nodoc
class _$DeleteSessionEventCopyWithImpl<$Res>
    implements $DeleteSessionEventCopyWith<$Res> {
  _$DeleteSessionEventCopyWithImpl(this._self, this._then);

  final DeleteSessionEvent _self;
  final $Res Function(DeleteSessionEvent) _then;

/// Create a copy of WorkoutEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sessionId = null,}) {
  return _then(DeleteSessionEvent(
null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class UpdateSessionRepsEvent implements WorkoutEvent {
  const UpdateSessionRepsEvent({required this.sessionId, required this.reps});
  

 final  String sessionId;
 final  int reps;

/// Create a copy of WorkoutEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateSessionRepsEventCopyWith<UpdateSessionRepsEvent> get copyWith => _$UpdateSessionRepsEventCopyWithImpl<UpdateSessionRepsEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateSessionRepsEvent&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.reps, reps) || other.reps == reps));
}


@override
int get hashCode => Object.hash(runtimeType,sessionId,reps);

@override
String toString() {
  return 'WorkoutEvent.updateSessionReps(sessionId: $sessionId, reps: $reps)';
}


}

/// @nodoc
abstract mixin class $UpdateSessionRepsEventCopyWith<$Res> implements $WorkoutEventCopyWith<$Res> {
  factory $UpdateSessionRepsEventCopyWith(UpdateSessionRepsEvent value, $Res Function(UpdateSessionRepsEvent) _then) = _$UpdateSessionRepsEventCopyWithImpl;
@useResult
$Res call({
 String sessionId, int reps
});




}
/// @nodoc
class _$UpdateSessionRepsEventCopyWithImpl<$Res>
    implements $UpdateSessionRepsEventCopyWith<$Res> {
  _$UpdateSessionRepsEventCopyWithImpl(this._self, this._then);

  final UpdateSessionRepsEvent _self;
  final $Res Function(UpdateSessionRepsEvent) _then;

/// Create a copy of WorkoutEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sessionId = null,Object? reps = null,}) {
  return _then(UpdateSessionRepsEvent(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class MarkSessionInHealthEvent implements WorkoutEvent {
  const MarkSessionInHealthEvent(this.sessionId);
  

 final  String sessionId;

/// Create a copy of WorkoutEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MarkSessionInHealthEventCopyWith<MarkSessionInHealthEvent> get copyWith => _$MarkSessionInHealthEventCopyWithImpl<MarkSessionInHealthEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MarkSessionInHealthEvent&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId));
}


@override
int get hashCode => Object.hash(runtimeType,sessionId);

@override
String toString() {
  return 'WorkoutEvent.markSessionInHealth(sessionId: $sessionId)';
}


}

/// @nodoc
abstract mixin class $MarkSessionInHealthEventCopyWith<$Res> implements $WorkoutEventCopyWith<$Res> {
  factory $MarkSessionInHealthEventCopyWith(MarkSessionInHealthEvent value, $Res Function(MarkSessionInHealthEvent) _then) = _$MarkSessionInHealthEventCopyWithImpl;
@useResult
$Res call({
 String sessionId
});




}
/// @nodoc
class _$MarkSessionInHealthEventCopyWithImpl<$Res>
    implements $MarkSessionInHealthEventCopyWith<$Res> {
  _$MarkSessionInHealthEventCopyWithImpl(this._self, this._then);

  final MarkSessionInHealthEvent _self;
  final $Res Function(MarkSessionInHealthEvent) _then;

/// Create a copy of WorkoutEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sessionId = null,}) {
  return _then(MarkSessionInHealthEvent(
null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class UpdatePreferencesEvent implements WorkoutEvent {
  const UpdatePreferencesEvent(this.preferences);
  

 final  WorkoutPreferences preferences;

/// Create a copy of WorkoutEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdatePreferencesEventCopyWith<UpdatePreferencesEvent> get copyWith => _$UpdatePreferencesEventCopyWithImpl<UpdatePreferencesEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdatePreferencesEvent&&(identical(other.preferences, preferences) || other.preferences == preferences));
}


@override
int get hashCode => Object.hash(runtimeType,preferences);

@override
String toString() {
  return 'WorkoutEvent.updatePreferences(preferences: $preferences)';
}


}

/// @nodoc
abstract mixin class $UpdatePreferencesEventCopyWith<$Res> implements $WorkoutEventCopyWith<$Res> {
  factory $UpdatePreferencesEventCopyWith(UpdatePreferencesEvent value, $Res Function(UpdatePreferencesEvent) _then) = _$UpdatePreferencesEventCopyWithImpl;
@useResult
$Res call({
 WorkoutPreferences preferences
});




}
/// @nodoc
class _$UpdatePreferencesEventCopyWithImpl<$Res>
    implements $UpdatePreferencesEventCopyWith<$Res> {
  _$UpdatePreferencesEventCopyWithImpl(this._self, this._then);

  final UpdatePreferencesEvent _self;
  final $Res Function(UpdatePreferencesEvent) _then;

/// Create a copy of WorkoutEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? preferences = null,}) {
  return _then(UpdatePreferencesEvent(
null == preferences ? _self.preferences : preferences // ignore: cast_nullable_to_non_nullable
as WorkoutPreferences,
  ));
}


}

/// @nodoc


class SyncWorkoutDataEvent implements WorkoutEvent {
  const SyncWorkoutDataEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncWorkoutDataEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'WorkoutEvent.sync()';
}


}




/// @nodoc


class ResetWorkoutDataEvent implements WorkoutEvent {
  const ResetWorkoutDataEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResetWorkoutDataEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'WorkoutEvent.reset()';
}


}




// dart format on
