// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProfileState<T> {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileState<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ProfileState<$T>()';
}


}

/// @nodoc
class $ProfileStateCopyWith<T,$Res>  {
$ProfileStateCopyWith(ProfileState<T> _, $Res Function(ProfileState<T>) __);
}


/// Adds pattern-matching-related methods to [ProfileState].
extension ProfileStatePatterns<T> on ProfileState<T> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial<T> value)?  initial,TResult Function( GetProfileLoading<T> value)?  getProfileLoading,TResult Function( GetProfileSuccess<T> value)?  getProfileSuccess,TResult Function( GetProfileError<T> value)?  getProfileError,TResult Function( UpdateProfileLoading<T> value)?  updateProfileLoading,TResult Function( UpdateProfileSuccess<T> value)?  updateProfileSuccess,TResult Function( UpdateProfileError<T> value)?  updateProfileError,TResult Function( LanguageSuccess<T> value)?  languageSuccess,TResult Function( LogoutLoading<T> value)?  logoutLoading,TResult Function( LogoutSuccess<T> value)?  logoutSuccess,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case GetProfileLoading() when getProfileLoading != null:
return getProfileLoading(_that);case GetProfileSuccess() when getProfileSuccess != null:
return getProfileSuccess(_that);case GetProfileError() when getProfileError != null:
return getProfileError(_that);case UpdateProfileLoading() when updateProfileLoading != null:
return updateProfileLoading(_that);case UpdateProfileSuccess() when updateProfileSuccess != null:
return updateProfileSuccess(_that);case UpdateProfileError() when updateProfileError != null:
return updateProfileError(_that);case LanguageSuccess() when languageSuccess != null:
return languageSuccess(_that);case LogoutLoading() when logoutLoading != null:
return logoutLoading(_that);case LogoutSuccess() when logoutSuccess != null:
return logoutSuccess(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial<T> value)  initial,required TResult Function( GetProfileLoading<T> value)  getProfileLoading,required TResult Function( GetProfileSuccess<T> value)  getProfileSuccess,required TResult Function( GetProfileError<T> value)  getProfileError,required TResult Function( UpdateProfileLoading<T> value)  updateProfileLoading,required TResult Function( UpdateProfileSuccess<T> value)  updateProfileSuccess,required TResult Function( UpdateProfileError<T> value)  updateProfileError,required TResult Function( LanguageSuccess<T> value)  languageSuccess,required TResult Function( LogoutLoading<T> value)  logoutLoading,required TResult Function( LogoutSuccess<T> value)  logoutSuccess,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case GetProfileLoading():
return getProfileLoading(_that);case GetProfileSuccess():
return getProfileSuccess(_that);case GetProfileError():
return getProfileError(_that);case UpdateProfileLoading():
return updateProfileLoading(_that);case UpdateProfileSuccess():
return updateProfileSuccess(_that);case UpdateProfileError():
return updateProfileError(_that);case LanguageSuccess():
return languageSuccess(_that);case LogoutLoading():
return logoutLoading(_that);case LogoutSuccess():
return logoutSuccess(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial<T> value)?  initial,TResult? Function( GetProfileLoading<T> value)?  getProfileLoading,TResult? Function( GetProfileSuccess<T> value)?  getProfileSuccess,TResult? Function( GetProfileError<T> value)?  getProfileError,TResult? Function( UpdateProfileLoading<T> value)?  updateProfileLoading,TResult? Function( UpdateProfileSuccess<T> value)?  updateProfileSuccess,TResult? Function( UpdateProfileError<T> value)?  updateProfileError,TResult? Function( LanguageSuccess<T> value)?  languageSuccess,TResult? Function( LogoutLoading<T> value)?  logoutLoading,TResult? Function( LogoutSuccess<T> value)?  logoutSuccess,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case GetProfileLoading() when getProfileLoading != null:
return getProfileLoading(_that);case GetProfileSuccess() when getProfileSuccess != null:
return getProfileSuccess(_that);case GetProfileError() when getProfileError != null:
return getProfileError(_that);case UpdateProfileLoading() when updateProfileLoading != null:
return updateProfileLoading(_that);case UpdateProfileSuccess() when updateProfileSuccess != null:
return updateProfileSuccess(_that);case UpdateProfileError() when updateProfileError != null:
return updateProfileError(_that);case LanguageSuccess() when languageSuccess != null:
return languageSuccess(_that);case LogoutLoading() when logoutLoading != null:
return logoutLoading(_that);case LogoutSuccess() when logoutSuccess != null:
return logoutSuccess(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  getProfileLoading,TResult Function()?  getProfileSuccess,TResult Function( String message)?  getProfileError,TResult Function()?  updateProfileLoading,TResult Function( String message)?  updateProfileSuccess,TResult Function( String message)?  updateProfileError,TResult Function( String selectedLanguage)?  languageSuccess,TResult Function()?  logoutLoading,TResult Function()?  logoutSuccess,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case GetProfileLoading() when getProfileLoading != null:
return getProfileLoading();case GetProfileSuccess() when getProfileSuccess != null:
return getProfileSuccess();case GetProfileError() when getProfileError != null:
return getProfileError(_that.message);case UpdateProfileLoading() when updateProfileLoading != null:
return updateProfileLoading();case UpdateProfileSuccess() when updateProfileSuccess != null:
return updateProfileSuccess(_that.message);case UpdateProfileError() when updateProfileError != null:
return updateProfileError(_that.message);case LanguageSuccess() when languageSuccess != null:
return languageSuccess(_that.selectedLanguage);case LogoutLoading() when logoutLoading != null:
return logoutLoading();case LogoutSuccess() when logoutSuccess != null:
return logoutSuccess();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  getProfileLoading,required TResult Function()  getProfileSuccess,required TResult Function( String message)  getProfileError,required TResult Function()  updateProfileLoading,required TResult Function( String message)  updateProfileSuccess,required TResult Function( String message)  updateProfileError,required TResult Function( String selectedLanguage)  languageSuccess,required TResult Function()  logoutLoading,required TResult Function()  logoutSuccess,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case GetProfileLoading():
return getProfileLoading();case GetProfileSuccess():
return getProfileSuccess();case GetProfileError():
return getProfileError(_that.message);case UpdateProfileLoading():
return updateProfileLoading();case UpdateProfileSuccess():
return updateProfileSuccess(_that.message);case UpdateProfileError():
return updateProfileError(_that.message);case LanguageSuccess():
return languageSuccess(_that.selectedLanguage);case LogoutLoading():
return logoutLoading();case LogoutSuccess():
return logoutSuccess();case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  getProfileLoading,TResult? Function()?  getProfileSuccess,TResult? Function( String message)?  getProfileError,TResult? Function()?  updateProfileLoading,TResult? Function( String message)?  updateProfileSuccess,TResult? Function( String message)?  updateProfileError,TResult? Function( String selectedLanguage)?  languageSuccess,TResult? Function()?  logoutLoading,TResult? Function()?  logoutSuccess,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case GetProfileLoading() when getProfileLoading != null:
return getProfileLoading();case GetProfileSuccess() when getProfileSuccess != null:
return getProfileSuccess();case GetProfileError() when getProfileError != null:
return getProfileError(_that.message);case UpdateProfileLoading() when updateProfileLoading != null:
return updateProfileLoading();case UpdateProfileSuccess() when updateProfileSuccess != null:
return updateProfileSuccess(_that.message);case UpdateProfileError() when updateProfileError != null:
return updateProfileError(_that.message);case LanguageSuccess() when languageSuccess != null:
return languageSuccess(_that.selectedLanguage);case LogoutLoading() when logoutLoading != null:
return logoutLoading();case LogoutSuccess() when logoutSuccess != null:
return logoutSuccess();case _:
  return null;

}
}

}

/// @nodoc


class _Initial<T> implements ProfileState<T> {
  const _Initial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ProfileState<$T>.initial()';
}


}




/// @nodoc


class GetProfileLoading<T> implements ProfileState<T> {
  const GetProfileLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetProfileLoading<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ProfileState<$T>.getProfileLoading()';
}


}




/// @nodoc


class GetProfileSuccess<T> implements ProfileState<T> {
  const GetProfileSuccess();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetProfileSuccess<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ProfileState<$T>.getProfileSuccess()';
}


}




/// @nodoc


class GetProfileError<T> implements ProfileState<T> {
  const GetProfileError(this.message);
  

 final  String message;

/// Create a copy of ProfileState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetProfileErrorCopyWith<T, GetProfileError<T>> get copyWith => _$GetProfileErrorCopyWithImpl<T, GetProfileError<T>>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetProfileError<T>&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'ProfileState<$T>.getProfileError(message: $message)';
}


}

/// @nodoc
abstract mixin class $GetProfileErrorCopyWith<T,$Res> implements $ProfileStateCopyWith<T, $Res> {
  factory $GetProfileErrorCopyWith(GetProfileError<T> value, $Res Function(GetProfileError<T>) _then) = _$GetProfileErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$GetProfileErrorCopyWithImpl<T,$Res>
    implements $GetProfileErrorCopyWith<T, $Res> {
  _$GetProfileErrorCopyWithImpl(this._self, this._then);

  final GetProfileError<T> _self;
  final $Res Function(GetProfileError<T>) _then;

/// Create a copy of ProfileState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(GetProfileError<T>(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class UpdateProfileLoading<T> implements ProfileState<T> {
  const UpdateProfileLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateProfileLoading<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ProfileState<$T>.updateProfileLoading()';
}


}




/// @nodoc


class UpdateProfileSuccess<T> implements ProfileState<T> {
  const UpdateProfileSuccess(this.message);
  

 final  String message;

/// Create a copy of ProfileState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateProfileSuccessCopyWith<T, UpdateProfileSuccess<T>> get copyWith => _$UpdateProfileSuccessCopyWithImpl<T, UpdateProfileSuccess<T>>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateProfileSuccess<T>&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'ProfileState<$T>.updateProfileSuccess(message: $message)';
}


}

/// @nodoc
abstract mixin class $UpdateProfileSuccessCopyWith<T,$Res> implements $ProfileStateCopyWith<T, $Res> {
  factory $UpdateProfileSuccessCopyWith(UpdateProfileSuccess<T> value, $Res Function(UpdateProfileSuccess<T>) _then) = _$UpdateProfileSuccessCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$UpdateProfileSuccessCopyWithImpl<T,$Res>
    implements $UpdateProfileSuccessCopyWith<T, $Res> {
  _$UpdateProfileSuccessCopyWithImpl(this._self, this._then);

  final UpdateProfileSuccess<T> _self;
  final $Res Function(UpdateProfileSuccess<T>) _then;

/// Create a copy of ProfileState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(UpdateProfileSuccess<T>(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class UpdateProfileError<T> implements ProfileState<T> {
  const UpdateProfileError(this.message);
  

 final  String message;

/// Create a copy of ProfileState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateProfileErrorCopyWith<T, UpdateProfileError<T>> get copyWith => _$UpdateProfileErrorCopyWithImpl<T, UpdateProfileError<T>>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateProfileError<T>&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'ProfileState<$T>.updateProfileError(message: $message)';
}


}

/// @nodoc
abstract mixin class $UpdateProfileErrorCopyWith<T,$Res> implements $ProfileStateCopyWith<T, $Res> {
  factory $UpdateProfileErrorCopyWith(UpdateProfileError<T> value, $Res Function(UpdateProfileError<T>) _then) = _$UpdateProfileErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$UpdateProfileErrorCopyWithImpl<T,$Res>
    implements $UpdateProfileErrorCopyWith<T, $Res> {
  _$UpdateProfileErrorCopyWithImpl(this._self, this._then);

  final UpdateProfileError<T> _self;
  final $Res Function(UpdateProfileError<T>) _then;

/// Create a copy of ProfileState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(UpdateProfileError<T>(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class LanguageSuccess<T> implements ProfileState<T> {
  const LanguageSuccess(this.selectedLanguage);
  

 final  String selectedLanguage;

/// Create a copy of ProfileState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LanguageSuccessCopyWith<T, LanguageSuccess<T>> get copyWith => _$LanguageSuccessCopyWithImpl<T, LanguageSuccess<T>>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LanguageSuccess<T>&&(identical(other.selectedLanguage, selectedLanguage) || other.selectedLanguage == selectedLanguage));
}


@override
int get hashCode => Object.hash(runtimeType,selectedLanguage);

@override
String toString() {
  return 'ProfileState<$T>.languageSuccess(selectedLanguage: $selectedLanguage)';
}


}

/// @nodoc
abstract mixin class $LanguageSuccessCopyWith<T,$Res> implements $ProfileStateCopyWith<T, $Res> {
  factory $LanguageSuccessCopyWith(LanguageSuccess<T> value, $Res Function(LanguageSuccess<T>) _then) = _$LanguageSuccessCopyWithImpl;
@useResult
$Res call({
 String selectedLanguage
});




}
/// @nodoc
class _$LanguageSuccessCopyWithImpl<T,$Res>
    implements $LanguageSuccessCopyWith<T, $Res> {
  _$LanguageSuccessCopyWithImpl(this._self, this._then);

  final LanguageSuccess<T> _self;
  final $Res Function(LanguageSuccess<T>) _then;

/// Create a copy of ProfileState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? selectedLanguage = null,}) {
  return _then(LanguageSuccess<T>(
null == selectedLanguage ? _self.selectedLanguage : selectedLanguage // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class LogoutLoading<T> implements ProfileState<T> {
  const LogoutLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LogoutLoading<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ProfileState<$T>.logoutLoading()';
}


}




/// @nodoc


class LogoutSuccess<T> implements ProfileState<T> {
  const LogoutSuccess();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LogoutSuccess<T>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ProfileState<$T>.logoutSuccess()';
}


}




// dart format on
