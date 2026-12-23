// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticeData implements DiagnosticableTreeMixin {

/// A short sentence without a full stop.
 String get message;/// What happens next, or what to do about it.
 String? get detail; NoticeTone get tone; String? get actionLabel; VoidCallback? get onAction;
/// Create a copy of NoticeData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeDataCopyWith<NoticeData> get copyWith => _$NoticeDataCopyWithImpl<NoticeData>(this as NoticeData, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'NoticeData'))
    ..add(DiagnosticsProperty('message', message))..add(DiagnosticsProperty('detail', detail))..add(DiagnosticsProperty('tone', tone))..add(DiagnosticsProperty('actionLabel', actionLabel))..add(DiagnosticsProperty('onAction', onAction));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeData&&(identical(other.message, message) || other.message == message)&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.tone, tone) || other.tone == tone)&&(identical(other.actionLabel, actionLabel) || other.actionLabel == actionLabel)&&(identical(other.onAction, onAction) || other.onAction == onAction));
}


@override
int get hashCode => Object.hash(runtimeType,message,detail,tone,actionLabel,onAction);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'NoticeData(message: $message, detail: $detail, tone: $tone, actionLabel: $actionLabel, onAction: $onAction)';
}


}

/// @nodoc
abstract mixin class $NoticeDataCopyWith<$Res>  {
  factory $NoticeDataCopyWith(NoticeData value, $Res Function(NoticeData) _then) = _$NoticeDataCopyWithImpl;
@useResult
$Res call({
 String message, String? detail, NoticeTone tone, String? actionLabel, VoidCallback? onAction
});




}
/// @nodoc
class _$NoticeDataCopyWithImpl<$Res>
    implements $NoticeDataCopyWith<$Res> {
  _$NoticeDataCopyWithImpl(this._self, this._then);

  final NoticeData _self;
  final $Res Function(NoticeData) _then;

/// Create a copy of NoticeData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = null,Object? detail = freezed,Object? tone = null,Object? actionLabel = freezed,Object? onAction = freezed,}) {
  return _then(_self.copyWith(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as NoticeTone,actionLabel: freezed == actionLabel ? _self.actionLabel : actionLabel // ignore: cast_nullable_to_non_nullable
as String?,onAction: freezed == onAction ? _self.onAction : onAction // ignore: cast_nullable_to_non_nullable
as VoidCallback?,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticeData].
extension NoticeDataPatterns on NoticeData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticeData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticeData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticeData value)  $default,){
final _that = this;
switch (_that) {
case _NoticeData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticeData value)?  $default,){
final _that = this;
switch (_that) {
case _NoticeData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String message,  String? detail,  NoticeTone tone,  String? actionLabel,  VoidCallback? onAction)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticeData() when $default != null:
return $default(_that.message,_that.detail,_that.tone,_that.actionLabel,_that.onAction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String message,  String? detail,  NoticeTone tone,  String? actionLabel,  VoidCallback? onAction)  $default,) {final _that = this;
switch (_that) {
case _NoticeData():
return $default(_that.message,_that.detail,_that.tone,_that.actionLabel,_that.onAction);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String message,  String? detail,  NoticeTone tone,  String? actionLabel,  VoidCallback? onAction)?  $default,) {final _that = this;
switch (_that) {
case _NoticeData() when $default != null:
return $default(_that.message,_that.detail,_that.tone,_that.actionLabel,_that.onAction);case _:
  return null;

}
}

}

/// @nodoc


class _NoticeData extends NoticeData with DiagnosticableTreeMixin {
  const _NoticeData({required this.message, this.detail, this.tone = NoticeTone.plain, this.actionLabel, this.onAction}): super._();
  

/// A short sentence without a full stop.
@override final  String message;
/// What happens next, or what to do about it.
@override final  String? detail;
@override@JsonKey() final  NoticeTone tone;
@override final  String? actionLabel;
@override final  VoidCallback? onAction;

/// Create a copy of NoticeData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticeDataCopyWith<_NoticeData> get copyWith => __$NoticeDataCopyWithImpl<_NoticeData>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'NoticeData'))
    ..add(DiagnosticsProperty('message', message))..add(DiagnosticsProperty('detail', detail))..add(DiagnosticsProperty('tone', tone))..add(DiagnosticsProperty('actionLabel', actionLabel))..add(DiagnosticsProperty('onAction', onAction));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticeData&&(identical(other.message, message) || other.message == message)&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.tone, tone) || other.tone == tone)&&(identical(other.actionLabel, actionLabel) || other.actionLabel == actionLabel)&&(identical(other.onAction, onAction) || other.onAction == onAction));
}


@override
int get hashCode => Object.hash(runtimeType,message,detail,tone,actionLabel,onAction);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'NoticeData(message: $message, detail: $detail, tone: $tone, actionLabel: $actionLabel, onAction: $onAction)';
}


}

/// @nodoc
abstract mixin class _$NoticeDataCopyWith<$Res> implements $NoticeDataCopyWith<$Res> {
  factory _$NoticeDataCopyWith(_NoticeData value, $Res Function(_NoticeData) _then) = __$NoticeDataCopyWithImpl;
@override @useResult
$Res call({
 String message, String? detail, NoticeTone tone, String? actionLabel, VoidCallback? onAction
});




}
/// @nodoc
class __$NoticeDataCopyWithImpl<$Res>
    implements _$NoticeDataCopyWith<$Res> {
  __$NoticeDataCopyWithImpl(this._self, this._then);

  final _NoticeData _self;
  final $Res Function(_NoticeData) _then;

/// Create a copy of NoticeData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,Object? detail = freezed,Object? tone = null,Object? actionLabel = freezed,Object? onAction = freezed,}) {
  return _then(_NoticeData(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as NoticeTone,actionLabel: freezed == actionLabel ? _self.actionLabel : actionLabel // ignore: cast_nullable_to_non_nullable
as String?,onAction: freezed == onAction ? _self.onAction : onAction // ignore: cast_nullable_to_non_nullable
as VoidCallback?,
  ));
}


}

// dart format on
