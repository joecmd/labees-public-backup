// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'forget_password_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ForgetPasswordState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ForgetPasswordState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ForgetPasswordState()';
}


}

/// @nodoc
class $ForgetPasswordStateCopyWith<$Res>  {
$ForgetPasswordStateCopyWith(ForgetPasswordState _, $Res Function(ForgetPasswordState) __);
}


/// Adds pattern-matching-related methods to [ForgetPasswordState].
extension ForgetPasswordStatePatterns on ForgetPasswordState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( SubmitNumberLoading value)?  submitNumberLoading,TResult Function( SubmitNumberSuccess value)?  submitNumberSuccess,TResult Function( SubmitNumberError value)?  submitNumberError,TResult Function( CodeLoading value)?  codeLoading,TResult Function( CodeError value)?  codeError,TResult Function( SubmitCodeSuccess value)?  submitCodeSuccess,TResult Function( ResetSuccess value)?  resetSuccess,TResult Function( ResendCodeSuccess value)?  resendCodeSuccess,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case SubmitNumberLoading() when submitNumberLoading != null:
return submitNumberLoading(_that);case SubmitNumberSuccess() when submitNumberSuccess != null:
return submitNumberSuccess(_that);case SubmitNumberError() when submitNumberError != null:
return submitNumberError(_that);case CodeLoading() when codeLoading != null:
return codeLoading(_that);case CodeError() when codeError != null:
return codeError(_that);case SubmitCodeSuccess() when submitCodeSuccess != null:
return submitCodeSuccess(_that);case ResetSuccess() when resetSuccess != null:
return resetSuccess(_that);case ResendCodeSuccess() when resendCodeSuccess != null:
return resendCodeSuccess(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( SubmitNumberLoading value)  submitNumberLoading,required TResult Function( SubmitNumberSuccess value)  submitNumberSuccess,required TResult Function( SubmitNumberError value)  submitNumberError,required TResult Function( CodeLoading value)  codeLoading,required TResult Function( CodeError value)  codeError,required TResult Function( SubmitCodeSuccess value)  submitCodeSuccess,required TResult Function( ResetSuccess value)  resetSuccess,required TResult Function( ResendCodeSuccess value)  resendCodeSuccess,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case SubmitNumberLoading():
return submitNumberLoading(_that);case SubmitNumberSuccess():
return submitNumberSuccess(_that);case SubmitNumberError():
return submitNumberError(_that);case CodeLoading():
return codeLoading(_that);case CodeError():
return codeError(_that);case SubmitCodeSuccess():
return submitCodeSuccess(_that);case ResetSuccess():
return resetSuccess(_that);case ResendCodeSuccess():
return resendCodeSuccess(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( SubmitNumberLoading value)?  submitNumberLoading,TResult? Function( SubmitNumberSuccess value)?  submitNumberSuccess,TResult? Function( SubmitNumberError value)?  submitNumberError,TResult? Function( CodeLoading value)?  codeLoading,TResult? Function( CodeError value)?  codeError,TResult? Function( SubmitCodeSuccess value)?  submitCodeSuccess,TResult? Function( ResetSuccess value)?  resetSuccess,TResult? Function( ResendCodeSuccess value)?  resendCodeSuccess,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case SubmitNumberLoading() when submitNumberLoading != null:
return submitNumberLoading(_that);case SubmitNumberSuccess() when submitNumberSuccess != null:
return submitNumberSuccess(_that);case SubmitNumberError() when submitNumberError != null:
return submitNumberError(_that);case CodeLoading() when codeLoading != null:
return codeLoading(_that);case CodeError() when codeError != null:
return codeError(_that);case SubmitCodeSuccess() when submitCodeSuccess != null:
return submitCodeSuccess(_that);case ResetSuccess() when resetSuccess != null:
return resetSuccess(_that);case ResendCodeSuccess() when resendCodeSuccess != null:
return resendCodeSuccess(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  submitNumberLoading,TResult Function( String message)?  submitNumberSuccess,TResult Function( String error)?  submitNumberError,TResult Function()?  codeLoading,TResult Function( String error)?  codeError,TResult Function( String message)?  submitCodeSuccess,TResult Function( String message)?  resetSuccess,TResult Function( String message)?  resendCodeSuccess,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case SubmitNumberLoading() when submitNumberLoading != null:
return submitNumberLoading();case SubmitNumberSuccess() when submitNumberSuccess != null:
return submitNumberSuccess(_that.message);case SubmitNumberError() when submitNumberError != null:
return submitNumberError(_that.error);case CodeLoading() when codeLoading != null:
return codeLoading();case CodeError() when codeError != null:
return codeError(_that.error);case SubmitCodeSuccess() when submitCodeSuccess != null:
return submitCodeSuccess(_that.message);case ResetSuccess() when resetSuccess != null:
return resetSuccess(_that.message);case ResendCodeSuccess() when resendCodeSuccess != null:
return resendCodeSuccess(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  submitNumberLoading,required TResult Function( String message)  submitNumberSuccess,required TResult Function( String error)  submitNumberError,required TResult Function()  codeLoading,required TResult Function( String error)  codeError,required TResult Function( String message)  submitCodeSuccess,required TResult Function( String message)  resetSuccess,required TResult Function( String message)  resendCodeSuccess,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case SubmitNumberLoading():
return submitNumberLoading();case SubmitNumberSuccess():
return submitNumberSuccess(_that.message);case SubmitNumberError():
return submitNumberError(_that.error);case CodeLoading():
return codeLoading();case CodeError():
return codeError(_that.error);case SubmitCodeSuccess():
return submitCodeSuccess(_that.message);case ResetSuccess():
return resetSuccess(_that.message);case ResendCodeSuccess():
return resendCodeSuccess(_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  submitNumberLoading,TResult? Function( String message)?  submitNumberSuccess,TResult? Function( String error)?  submitNumberError,TResult? Function()?  codeLoading,TResult? Function( String error)?  codeError,TResult? Function( String message)?  submitCodeSuccess,TResult? Function( String message)?  resetSuccess,TResult? Function( String message)?  resendCodeSuccess,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case SubmitNumberLoading() when submitNumberLoading != null:
return submitNumberLoading();case SubmitNumberSuccess() when submitNumberSuccess != null:
return submitNumberSuccess(_that.message);case SubmitNumberError() when submitNumberError != null:
return submitNumberError(_that.error);case CodeLoading() when codeLoading != null:
return codeLoading();case CodeError() when codeError != null:
return codeError(_that.error);case SubmitCodeSuccess() when submitCodeSuccess != null:
return submitCodeSuccess(_that.message);case ResetSuccess() when resetSuccess != null:
return resetSuccess(_that.message);case ResendCodeSuccess() when resendCodeSuccess != null:
return resendCodeSuccess(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements ForgetPasswordState {
  const _Initial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ForgetPasswordState.initial()';
}


}




/// @nodoc


class SubmitNumberLoading implements ForgetPasswordState {
  const SubmitNumberLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubmitNumberLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ForgetPasswordState.submitNumberLoading()';
}


}




/// @nodoc


class SubmitNumberSuccess implements ForgetPasswordState {
  const SubmitNumberSuccess(this.message);
  

 final  String message;

/// Create a copy of ForgetPasswordState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubmitNumberSuccessCopyWith<SubmitNumberSuccess> get copyWith => _$SubmitNumberSuccessCopyWithImpl<SubmitNumberSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubmitNumberSuccess&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'ForgetPasswordState.submitNumberSuccess(message: $message)';
}


}

/// @nodoc
abstract mixin class $SubmitNumberSuccessCopyWith<$Res> implements $ForgetPasswordStateCopyWith<$Res> {
  factory $SubmitNumberSuccessCopyWith(SubmitNumberSuccess value, $Res Function(SubmitNumberSuccess) _then) = _$SubmitNumberSuccessCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$SubmitNumberSuccessCopyWithImpl<$Res>
    implements $SubmitNumberSuccessCopyWith<$Res> {
  _$SubmitNumberSuccessCopyWithImpl(this._self, this._then);

  final SubmitNumberSuccess _self;
  final $Res Function(SubmitNumberSuccess) _then;

/// Create a copy of ForgetPasswordState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(SubmitNumberSuccess(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SubmitNumberError implements ForgetPasswordState {
  const SubmitNumberError(this.error);
  

 final  String error;

/// Create a copy of ForgetPasswordState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubmitNumberErrorCopyWith<SubmitNumberError> get copyWith => _$SubmitNumberErrorCopyWithImpl<SubmitNumberError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubmitNumberError&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,error);

@override
String toString() {
  return 'ForgetPasswordState.submitNumberError(error: $error)';
}


}

/// @nodoc
abstract mixin class $SubmitNumberErrorCopyWith<$Res> implements $ForgetPasswordStateCopyWith<$Res> {
  factory $SubmitNumberErrorCopyWith(SubmitNumberError value, $Res Function(SubmitNumberError) _then) = _$SubmitNumberErrorCopyWithImpl;
@useResult
$Res call({
 String error
});




}
/// @nodoc
class _$SubmitNumberErrorCopyWithImpl<$Res>
    implements $SubmitNumberErrorCopyWith<$Res> {
  _$SubmitNumberErrorCopyWithImpl(this._self, this._then);

  final SubmitNumberError _self;
  final $Res Function(SubmitNumberError) _then;

/// Create a copy of ForgetPasswordState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(SubmitNumberError(
null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CodeLoading implements ForgetPasswordState {
  const CodeLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ForgetPasswordState.codeLoading()';
}


}




/// @nodoc


class CodeError implements ForgetPasswordState {
  const CodeError(this.error);
  

 final  String error;

/// Create a copy of ForgetPasswordState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodeErrorCopyWith<CodeError> get copyWith => _$CodeErrorCopyWithImpl<CodeError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeError&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,error);

@override
String toString() {
  return 'ForgetPasswordState.codeError(error: $error)';
}


}

/// @nodoc
abstract mixin class $CodeErrorCopyWith<$Res> implements $ForgetPasswordStateCopyWith<$Res> {
  factory $CodeErrorCopyWith(CodeError value, $Res Function(CodeError) _then) = _$CodeErrorCopyWithImpl;
@useResult
$Res call({
 String error
});




}
/// @nodoc
class _$CodeErrorCopyWithImpl<$Res>
    implements $CodeErrorCopyWith<$Res> {
  _$CodeErrorCopyWithImpl(this._self, this._then);

  final CodeError _self;
  final $Res Function(CodeError) _then;

/// Create a copy of ForgetPasswordState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(CodeError(
null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SubmitCodeSuccess implements ForgetPasswordState {
  const SubmitCodeSuccess(this.message);
  

 final  String message;

/// Create a copy of ForgetPasswordState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubmitCodeSuccessCopyWith<SubmitCodeSuccess> get copyWith => _$SubmitCodeSuccessCopyWithImpl<SubmitCodeSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubmitCodeSuccess&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'ForgetPasswordState.submitCodeSuccess(message: $message)';
}


}

/// @nodoc
abstract mixin class $SubmitCodeSuccessCopyWith<$Res> implements $ForgetPasswordStateCopyWith<$Res> {
  factory $SubmitCodeSuccessCopyWith(SubmitCodeSuccess value, $Res Function(SubmitCodeSuccess) _then) = _$SubmitCodeSuccessCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$SubmitCodeSuccessCopyWithImpl<$Res>
    implements $SubmitCodeSuccessCopyWith<$Res> {
  _$SubmitCodeSuccessCopyWithImpl(this._self, this._then);

  final SubmitCodeSuccess _self;
  final $Res Function(SubmitCodeSuccess) _then;

/// Create a copy of ForgetPasswordState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(SubmitCodeSuccess(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ResetSuccess implements ForgetPasswordState {
  const ResetSuccess(this.message);


 final  String message;

/// Create a copy of ForgetPasswordState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResetSuccessCopyWith<ResetSuccess> get copyWith => _$ResetSuccessCopyWithImpl<ResetSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResetSuccess&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'ForgetPasswordState.resetSuccess(message: $message)';
}


}

/// @nodoc
abstract mixin class $ResetSuccessCopyWith<$Res> implements $ForgetPasswordStateCopyWith<$Res> {
  factory $ResetSuccessCopyWith(ResetSuccess value, $Res Function(ResetSuccess) _then) = _$ResetSuccessCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$ResetSuccessCopyWithImpl<$Res>
    implements $ResetSuccessCopyWith<$Res> {
  _$ResetSuccessCopyWithImpl(this._self, this._then);

  final ResetSuccess _self;
  final $Res Function(ResetSuccess) _then;

/// Create a copy of ForgetPasswordState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(ResetSuccess(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ResendCodeSuccess implements ForgetPasswordState {
  const ResendCodeSuccess(this.message);
  

 final  String message;

/// Create a copy of ForgetPasswordState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResendCodeSuccessCopyWith<ResendCodeSuccess> get copyWith => _$ResendCodeSuccessCopyWithImpl<ResendCodeSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResendCodeSuccess&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'ForgetPasswordState.resendCodeSuccess(message: $message)';
}


}

/// @nodoc
abstract mixin class $ResendCodeSuccessCopyWith<$Res> implements $ForgetPasswordStateCopyWith<$Res> {
  factory $ResendCodeSuccessCopyWith(ResendCodeSuccess value, $Res Function(ResendCodeSuccess) _then) = _$ResendCodeSuccessCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$ResendCodeSuccessCopyWithImpl<$Res>
    implements $ResendCodeSuccessCopyWith<$Res> {
  _$ResendCodeSuccessCopyWithImpl(this._self, this._then);

  final ResendCodeSuccess _self;
  final $Res Function(ResendCodeSuccess) _then;

/// Create a copy of ForgetPasswordState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(ResendCodeSuccess(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
