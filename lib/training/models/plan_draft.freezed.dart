// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plan_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlanDraft {

/// Full push-ups in a row.
 int get fullBest;/// Push-ups in a row from the knees. Kept apart from [fullBest], so
/// looking at one never loses the other.
 int get kneesBest; bool get isOnKnees;/// The camera counted the best. Otherwise it is a guess.
 bool get isMeasured; List<int> get weekdays; bool get remindersEnabled; int get reminderHour; int get reminderMinute; TrainingGoal get goal;/// Null until someone picks a target of their own.
 int? get chosenTarget; int get weeks;
/// Create a copy of PlanDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanDraftCopyWith<PlanDraft> get copyWith => _$PlanDraftCopyWithImpl<PlanDraft>(this as PlanDraft, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanDraft&&(identical(other.fullBest, fullBest) || other.fullBest == fullBest)&&(identical(other.kneesBest, kneesBest) || other.kneesBest == kneesBest)&&(identical(other.isOnKnees, isOnKnees) || other.isOnKnees == isOnKnees)&&(identical(other.isMeasured, isMeasured) || other.isMeasured == isMeasured)&&const DeepCollectionEquality().equals(other.weekdays, weekdays)&&(identical(other.remindersEnabled, remindersEnabled) || other.remindersEnabled == remindersEnabled)&&(identical(other.reminderHour, reminderHour) || other.reminderHour == reminderHour)&&(identical(other.reminderMinute, reminderMinute) || other.reminderMinute == reminderMinute)&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.chosenTarget, chosenTarget) || other.chosenTarget == chosenTarget)&&(identical(other.weeks, weeks) || other.weeks == weeks));
}


@override
int get hashCode => Object.hash(runtimeType,fullBest,kneesBest,isOnKnees,isMeasured,const DeepCollectionEquality().hash(weekdays),remindersEnabled,reminderHour,reminderMinute,goal,chosenTarget,weeks);

@override
String toString() {
  return 'PlanDraft(fullBest: $fullBest, kneesBest: $kneesBest, isOnKnees: $isOnKnees, isMeasured: $isMeasured, weekdays: $weekdays, remindersEnabled: $remindersEnabled, reminderHour: $reminderHour, reminderMinute: $reminderMinute, goal: $goal, chosenTarget: $chosenTarget, weeks: $weeks)';
}


}

/// @nodoc
abstract mixin class $PlanDraftCopyWith<$Res>  {
  factory $PlanDraftCopyWith(PlanDraft value, $Res Function(PlanDraft) _then) = _$PlanDraftCopyWithImpl;
@useResult
$Res call({
 int fullBest, int kneesBest, bool isOnKnees, bool isMeasured, List<int> weekdays, bool remindersEnabled, int reminderHour, int reminderMinute, TrainingGoal goal, int? chosenTarget, int weeks
});




}
/// @nodoc
class _$PlanDraftCopyWithImpl<$Res>
    implements $PlanDraftCopyWith<$Res> {
  _$PlanDraftCopyWithImpl(this._self, this._then);

  final PlanDraft _self;
  final $Res Function(PlanDraft) _then;

/// Create a copy of PlanDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fullBest = null,Object? kneesBest = null,Object? isOnKnees = null,Object? isMeasured = null,Object? weekdays = null,Object? remindersEnabled = null,Object? reminderHour = null,Object? reminderMinute = null,Object? goal = null,Object? chosenTarget = freezed,Object? weeks = null,}) {
  return _then(_self.copyWith(
fullBest: null == fullBest ? _self.fullBest : fullBest // ignore: cast_nullable_to_non_nullable
as int,kneesBest: null == kneesBest ? _self.kneesBest : kneesBest // ignore: cast_nullable_to_non_nullable
as int,isOnKnees: null == isOnKnees ? _self.isOnKnees : isOnKnees // ignore: cast_nullable_to_non_nullable
as bool,isMeasured: null == isMeasured ? _self.isMeasured : isMeasured // ignore: cast_nullable_to_non_nullable
as bool,weekdays: null == weekdays ? _self.weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as List<int>,remindersEnabled: null == remindersEnabled ? _self.remindersEnabled : remindersEnabled // ignore: cast_nullable_to_non_nullable
as bool,reminderHour: null == reminderHour ? _self.reminderHour : reminderHour // ignore: cast_nullable_to_non_nullable
as int,reminderMinute: null == reminderMinute ? _self.reminderMinute : reminderMinute // ignore: cast_nullable_to_non_nullable
as int,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as TrainingGoal,chosenTarget: freezed == chosenTarget ? _self.chosenTarget : chosenTarget // ignore: cast_nullable_to_non_nullable
as int?,weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanDraft].
extension PlanDraftPatterns on PlanDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanDraft value)  $default,){
final _that = this;
switch (_that) {
case _PlanDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanDraft value)?  $default,){
final _that = this;
switch (_that) {
case _PlanDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int fullBest,  int kneesBest,  bool isOnKnees,  bool isMeasured,  List<int> weekdays,  bool remindersEnabled,  int reminderHour,  int reminderMinute,  TrainingGoal goal,  int? chosenTarget,  int weeks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanDraft() when $default != null:
return $default(_that.fullBest,_that.kneesBest,_that.isOnKnees,_that.isMeasured,_that.weekdays,_that.remindersEnabled,_that.reminderHour,_that.reminderMinute,_that.goal,_that.chosenTarget,_that.weeks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int fullBest,  int kneesBest,  bool isOnKnees,  bool isMeasured,  List<int> weekdays,  bool remindersEnabled,  int reminderHour,  int reminderMinute,  TrainingGoal goal,  int? chosenTarget,  int weeks)  $default,) {final _that = this;
switch (_that) {
case _PlanDraft():
return $default(_that.fullBest,_that.kneesBest,_that.isOnKnees,_that.isMeasured,_that.weekdays,_that.remindersEnabled,_that.reminderHour,_that.reminderMinute,_that.goal,_that.chosenTarget,_that.weeks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int fullBest,  int kneesBest,  bool isOnKnees,  bool isMeasured,  List<int> weekdays,  bool remindersEnabled,  int reminderHour,  int reminderMinute,  TrainingGoal goal,  int? chosenTarget,  int weeks)?  $default,) {final _that = this;
switch (_that) {
case _PlanDraft() when $default != null:
return $default(_that.fullBest,_that.kneesBest,_that.isOnKnees,_that.isMeasured,_that.weekdays,_that.remindersEnabled,_that.reminderHour,_that.reminderMinute,_that.goal,_that.chosenTarget,_that.weeks);case _:
  return null;

}
}

}

/// @nodoc


class _PlanDraft extends PlanDraft {
  const _PlanDraft({this.fullBest = 10, this.kneesBest = 6, this.isOnKnees = false, this.isMeasured = false, final  List<int> weekdays = PlanDraft.usualDays, this.remindersEnabled = true, this.reminderHour = 7, this.reminderMinute = 0, this.goal = TrainingGoal.increaseMaximum, this.chosenTarget, this.weeks = 12}): _weekdays = weekdays,super._();
  

/// Full push-ups in a row.
@override@JsonKey() final  int fullBest;
/// Push-ups in a row from the knees. Kept apart from [fullBest], so
/// looking at one never loses the other.
@override@JsonKey() final  int kneesBest;
@override@JsonKey() final  bool isOnKnees;
/// The camera counted the best. Otherwise it is a guess.
@override@JsonKey() final  bool isMeasured;
 final  List<int> _weekdays;
@override@JsonKey() List<int> get weekdays {
  if (_weekdays is EqualUnmodifiableListView) return _weekdays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weekdays);
}

@override@JsonKey() final  bool remindersEnabled;
@override@JsonKey() final  int reminderHour;
@override@JsonKey() final  int reminderMinute;
@override@JsonKey() final  TrainingGoal goal;
/// Null until someone picks a target of their own.
@override final  int? chosenTarget;
@override@JsonKey() final  int weeks;

/// Create a copy of PlanDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanDraftCopyWith<_PlanDraft> get copyWith => __$PlanDraftCopyWithImpl<_PlanDraft>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanDraft&&(identical(other.fullBest, fullBest) || other.fullBest == fullBest)&&(identical(other.kneesBest, kneesBest) || other.kneesBest == kneesBest)&&(identical(other.isOnKnees, isOnKnees) || other.isOnKnees == isOnKnees)&&(identical(other.isMeasured, isMeasured) || other.isMeasured == isMeasured)&&const DeepCollectionEquality().equals(other._weekdays, _weekdays)&&(identical(other.remindersEnabled, remindersEnabled) || other.remindersEnabled == remindersEnabled)&&(identical(other.reminderHour, reminderHour) || other.reminderHour == reminderHour)&&(identical(other.reminderMinute, reminderMinute) || other.reminderMinute == reminderMinute)&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.chosenTarget, chosenTarget) || other.chosenTarget == chosenTarget)&&(identical(other.weeks, weeks) || other.weeks == weeks));
}


@override
int get hashCode => Object.hash(runtimeType,fullBest,kneesBest,isOnKnees,isMeasured,const DeepCollectionEquality().hash(_weekdays),remindersEnabled,reminderHour,reminderMinute,goal,chosenTarget,weeks);

@override
String toString() {
  return 'PlanDraft(fullBest: $fullBest, kneesBest: $kneesBest, isOnKnees: $isOnKnees, isMeasured: $isMeasured, weekdays: $weekdays, remindersEnabled: $remindersEnabled, reminderHour: $reminderHour, reminderMinute: $reminderMinute, goal: $goal, chosenTarget: $chosenTarget, weeks: $weeks)';
}


}

/// @nodoc
abstract mixin class _$PlanDraftCopyWith<$Res> implements $PlanDraftCopyWith<$Res> {
  factory _$PlanDraftCopyWith(_PlanDraft value, $Res Function(_PlanDraft) _then) = __$PlanDraftCopyWithImpl;
@override @useResult
$Res call({
 int fullBest, int kneesBest, bool isOnKnees, bool isMeasured, List<int> weekdays, bool remindersEnabled, int reminderHour, int reminderMinute, TrainingGoal goal, int? chosenTarget, int weeks
});




}
/// @nodoc
class __$PlanDraftCopyWithImpl<$Res>
    implements _$PlanDraftCopyWith<$Res> {
  __$PlanDraftCopyWithImpl(this._self, this._then);

  final _PlanDraft _self;
  final $Res Function(_PlanDraft) _then;

/// Create a copy of PlanDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fullBest = null,Object? kneesBest = null,Object? isOnKnees = null,Object? isMeasured = null,Object? weekdays = null,Object? remindersEnabled = null,Object? reminderHour = null,Object? reminderMinute = null,Object? goal = null,Object? chosenTarget = freezed,Object? weeks = null,}) {
  return _then(_PlanDraft(
fullBest: null == fullBest ? _self.fullBest : fullBest // ignore: cast_nullable_to_non_nullable
as int,kneesBest: null == kneesBest ? _self.kneesBest : kneesBest // ignore: cast_nullable_to_non_nullable
as int,isOnKnees: null == isOnKnees ? _self.isOnKnees : isOnKnees // ignore: cast_nullable_to_non_nullable
as bool,isMeasured: null == isMeasured ? _self.isMeasured : isMeasured // ignore: cast_nullable_to_non_nullable
as bool,weekdays: null == weekdays ? _self._weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as List<int>,remindersEnabled: null == remindersEnabled ? _self.remindersEnabled : remindersEnabled // ignore: cast_nullable_to_non_nullable
as bool,reminderHour: null == reminderHour ? _self.reminderHour : reminderHour // ignore: cast_nullable_to_non_nullable
as int,reminderMinute: null == reminderMinute ? _self.reminderMinute : reminderMinute // ignore: cast_nullable_to_non_nullable
as int,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as TrainingGoal,chosenTarget: freezed == chosenTarget ? _self.chosenTarget : chosenTarget // ignore: cast_nullable_to_non_nullable
as int?,weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
