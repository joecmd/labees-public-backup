// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notifications_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotificationsState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NotificationsState()';
}


}

/// @nodoc
class $NotificationsStateCopyWith<$Res>  {
$NotificationsStateCopyWith(NotificationsState _, $Res Function(NotificationsState) __);
}


/// Adds pattern-matching-related methods to [NotificationsState].
extension NotificationsStatePatterns on NotificationsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( NotificationsLoading value)?  notificationsLoading,TResult Function( NotificationsSuccess value)?  notificationsSuccess,TResult Function( NotificationsError value)?  notificationsError,TResult Function( MarkAllReadLoading value)?  markAllReadLoading,TResult Function( MarkAllReadSuccess value)?  markAllReadSuccess,TResult Function( MarkAllReadError value)?  markAllReadError,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case NotificationsLoading() when notificationsLoading != null:
return notificationsLoading(_that);case NotificationsSuccess() when notificationsSuccess != null:
return notificationsSuccess(_that);case NotificationsError() when notificationsError != null:
return notificationsError(_that);case MarkAllReadLoading() when markAllReadLoading != null:
return markAllReadLoading(_that);case MarkAllReadSuccess() when markAllReadSuccess != null:
return markAllReadSuccess(_that);case MarkAllReadError() when markAllReadError != null:
return markAllReadError(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( NotificationsLoading value)  notificationsLoading,required TResult Function( NotificationsSuccess value)  notificationsSuccess,required TResult Function( NotificationsError value)  notificationsError,required TResult Function( MarkAllReadLoading value)  markAllReadLoading,required TResult Function( MarkAllReadSuccess value)  markAllReadSuccess,required TResult Function( MarkAllReadError value)  markAllReadError,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case NotificationsLoading():
return notificationsLoading(_that);case NotificationsSuccess():
return notificationsSuccess(_that);case NotificationsError():
return notificationsError(_that);case MarkAllReadLoading():
return markAllReadLoading(_that);case MarkAllReadSuccess():
return markAllReadSuccess(_that);case MarkAllReadError():
return markAllReadError(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( NotificationsLoading value)?  notificationsLoading,TResult? Function( NotificationsSuccess value)?  notificationsSuccess,TResult? Function( NotificationsError value)?  notificationsError,TResult? Function( MarkAllReadLoading value)?  markAllReadLoading,TResult? Function( MarkAllReadSuccess value)?  markAllReadSuccess,TResult? Function( MarkAllReadError value)?  markAllReadError,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case NotificationsLoading() when notificationsLoading != null:
return notificationsLoading(_that);case NotificationsSuccess() when notificationsSuccess != null:
return notificationsSuccess(_that);case NotificationsError() when notificationsError != null:
return notificationsError(_that);case MarkAllReadLoading() when markAllReadLoading != null:
return markAllReadLoading(_that);case MarkAllReadSuccess() when markAllReadSuccess != null:
return markAllReadSuccess(_that);case MarkAllReadError() when markAllReadError != null:
return markAllReadError(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  notificationsLoading,TResult Function( NotificationsResponseModel data)?  notificationsSuccess,TResult Function( String message)?  notificationsError,TResult Function()?  markAllReadLoading,TResult Function()?  markAllReadSuccess,TResult Function( String message)?  markAllReadError,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case NotificationsLoading() when notificationsLoading != null:
return notificationsLoading();case NotificationsSuccess() when notificationsSuccess != null:
return notificationsSuccess(_that.data);case NotificationsError() when notificationsError != null:
return notificationsError(_that.message);case MarkAllReadLoading() when markAllReadLoading != null:
return markAllReadLoading();case MarkAllReadSuccess() when markAllReadSuccess != null:
return markAllReadSuccess();case MarkAllReadError() when markAllReadError != null:
return markAllReadError(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  notificationsLoading,required TResult Function( NotificationsResponseModel data)  notificationsSuccess,required TResult Function( String message)  notificationsError,required TResult Function()  markAllReadLoading,required TResult Function()  markAllReadSuccess,required TResult Function( String message)  markAllReadError,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case NotificationsLoading():
return notificationsLoading();case NotificationsSuccess():
return notificationsSuccess(_that.data);case NotificationsError():
return notificationsError(_that.message);case MarkAllReadLoading():
return markAllReadLoading();case MarkAllReadSuccess():
return markAllReadSuccess();case MarkAllReadError():
return markAllReadError(_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  notificationsLoading,TResult? Function( NotificationsResponseModel data)?  notificationsSuccess,TResult? Function( String message)?  notificationsError,TResult? Function()?  markAllReadLoading,TResult? Function()?  markAllReadSuccess,TResult? Function( String message)?  markAllReadError,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case NotificationsLoading() when notificationsLoading != null:
return notificationsLoading();case NotificationsSuccess() when notificationsSuccess != null:
return notificationsSuccess(_that.data);case NotificationsError() when notificationsError != null:
return notificationsError(_that.message);case MarkAllReadLoading() when markAllReadLoading != null:
return markAllReadLoading();case MarkAllReadSuccess() when markAllReadSuccess != null:
return markAllReadSuccess();case MarkAllReadError() when markAllReadError != null:
return markAllReadError(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements NotificationsState {
  const _Initial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NotificationsState.initial()';
}


}




/// @nodoc


class NotificationsLoading implements NotificationsState {
  const NotificationsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NotificationsState.notificationsLoading()';
}


}




/// @nodoc


class NotificationsSuccess implements NotificationsState {
  const NotificationsSuccess(this.data);
  

 final  NotificationsResponseModel data;

/// Create a copy of NotificationsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationsSuccessCopyWith<NotificationsSuccess> get copyWith => _$NotificationsSuccessCopyWithImpl<NotificationsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsSuccess&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode => Object.hash(runtimeType,data);

@override
String toString() {
  return 'NotificationsState.notificationsSuccess(data: $data)';
}


}

/// @nodoc
abstract mixin class $NotificationsSuccessCopyWith<$Res> implements $NotificationsStateCopyWith<$Res> {
  factory $NotificationsSuccessCopyWith(NotificationsSuccess value, $Res Function(NotificationsSuccess) _then) = _$NotificationsSuccessCopyWithImpl;
@useResult
$Res call({
 NotificationsResponseModel data
});




}
/// @nodoc
class _$NotificationsSuccessCopyWithImpl<$Res>
    implements $NotificationsSuccessCopyWith<$Res> {
  _$NotificationsSuccessCopyWithImpl(this._self, this._then);

  final NotificationsSuccess _self;
  final $Res Function(NotificationsSuccess) _then;

/// Create a copy of NotificationsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(NotificationsSuccess(
null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NotificationsResponseModel,
  ));
}


}

/// @nodoc


class NotificationsError implements NotificationsState {
  const NotificationsError(this.message);
  

 final  String message;

/// Create a copy of NotificationsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationsErrorCopyWith<NotificationsError> get copyWith => _$NotificationsErrorCopyWithImpl<NotificationsError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'NotificationsState.notificationsError(message: $message)';
}


}

/// @nodoc
abstract mixin class $NotificationsErrorCopyWith<$Res> implements $NotificationsStateCopyWith<$Res> {
  factory $NotificationsErrorCopyWith(NotificationsError value, $Res Function(NotificationsError) _then) = _$NotificationsErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$NotificationsErrorCopyWithImpl<$Res>
    implements $NotificationsErrorCopyWith<$Res> {
  _$NotificationsErrorCopyWithImpl(this._self, this._then);

  final NotificationsError _self;
  final $Res Function(NotificationsError) _then;

/// Create a copy of NotificationsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(NotificationsError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class MarkAllReadLoading implements NotificationsState {
  const MarkAllReadLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MarkAllReadLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NotificationsState.markAllReadLoading()';
}


}




/// @nodoc


class MarkAllReadSuccess implements NotificationsState {
  const MarkAllReadSuccess();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MarkAllReadSuccess);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NotificationsState.markAllReadSuccess()';
}


}




/// @nodoc


class MarkAllReadError implements NotificationsState {
  const MarkAllReadError(this.message);
  

 final  String message;

/// Create a copy of NotificationsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MarkAllReadErrorCopyWith<MarkAllReadError> get copyWith => _$MarkAllReadErrorCopyWithImpl<MarkAllReadError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MarkAllReadError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'NotificationsState.markAllReadError(message: $message)';
}


}

/// @nodoc
abstract mixin class $MarkAllReadErrorCopyWith<$Res> implements $NotificationsStateCopyWith<$Res> {
  factory $MarkAllReadErrorCopyWith(MarkAllReadError value, $Res Function(MarkAllReadError) _then) = _$MarkAllReadErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$MarkAllReadErrorCopyWithImpl<$Res>
    implements $MarkAllReadErrorCopyWith<$Res> {
  _$MarkAllReadErrorCopyWithImpl(this._self, this._then);

  final MarkAllReadError _self;
  final $Res Function(MarkAllReadError) _then;

/// Create a copy of NotificationsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(MarkAllReadError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
