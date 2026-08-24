// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'banners_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BannersState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BannersState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BannersState()';
}


}

/// @nodoc
class $BannersStateCopyWith<$Res>  {
$BannersStateCopyWith(BannersState _, $Res Function(BannersState) __);
}


/// Adds pattern-matching-related methods to [BannersState].
extension BannersStatePatterns on BannersState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( BannersLoading value)?  loading,TResult Function( BannersSuccess value)?  success,TResult Function( BannersError value)?  error,TResult Function( BannersSaving value)?  saving,TResult Function( BannersSaved value)?  saved,TResult Function( BannersSaveError value)?  saveError,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case BannersLoading() when loading != null:
return loading(_that);case BannersSuccess() when success != null:
return success(_that);case BannersError() when error != null:
return error(_that);case BannersSaving() when saving != null:
return saving(_that);case BannersSaved() when saved != null:
return saved(_that);case BannersSaveError() when saveError != null:
return saveError(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( BannersLoading value)  loading,required TResult Function( BannersSuccess value)  success,required TResult Function( BannersError value)  error,required TResult Function( BannersSaving value)  saving,required TResult Function( BannersSaved value)  saved,required TResult Function( BannersSaveError value)  saveError,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case BannersLoading():
return loading(_that);case BannersSuccess():
return success(_that);case BannersError():
return error(_that);case BannersSaving():
return saving(_that);case BannersSaved():
return saved(_that);case BannersSaveError():
return saveError(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( BannersLoading value)?  loading,TResult? Function( BannersSuccess value)?  success,TResult? Function( BannersError value)?  error,TResult? Function( BannersSaving value)?  saving,TResult? Function( BannersSaved value)?  saved,TResult? Function( BannersSaveError value)?  saveError,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case BannersLoading() when loading != null:
return loading(_that);case BannersSuccess() when success != null:
return success(_that);case BannersError() when error != null:
return error(_that);case BannersSaving() when saving != null:
return saving(_that);case BannersSaved() when saved != null:
return saved(_that);case BannersSaveError() when saveError != null:
return saveError(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<BannerModel> banners)?  success,TResult Function( String message)?  error,TResult Function()?  saving,TResult Function()?  saved,TResult Function( String message)?  saveError,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case BannersLoading() when loading != null:
return loading();case BannersSuccess() when success != null:
return success(_that.banners);case BannersError() when error != null:
return error(_that.message);case BannersSaving() when saving != null:
return saving();case BannersSaved() when saved != null:
return saved();case BannersSaveError() when saveError != null:
return saveError(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<BannerModel> banners)  success,required TResult Function( String message)  error,required TResult Function()  saving,required TResult Function()  saved,required TResult Function( String message)  saveError,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case BannersLoading():
return loading();case BannersSuccess():
return success(_that.banners);case BannersError():
return error(_that.message);case BannersSaving():
return saving();case BannersSaved():
return saved();case BannersSaveError():
return saveError(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<BannerModel> banners)?  success,TResult? Function( String message)?  error,TResult? Function()?  saving,TResult? Function()?  saved,TResult? Function( String message)?  saveError,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case BannersLoading() when loading != null:
return loading();case BannersSuccess() when success != null:
return success(_that.banners);case BannersError() when error != null:
return error(_that.message);case BannersSaving() when saving != null:
return saving();case BannersSaved() when saved != null:
return saved();case BannersSaveError() when saveError != null:
return saveError(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements BannersState {
  const _Initial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BannersState.initial()';
}


}




/// @nodoc


class BannersLoading implements BannersState {
  const BannersLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BannersLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BannersState.loading()';
}


}




/// @nodoc


class BannersSuccess implements BannersState {
  const BannersSuccess(final  List<BannerModel> banners): _banners = banners;
  

 final  List<BannerModel> _banners;
 List<BannerModel> get banners {
  if (_banners is EqualUnmodifiableListView) return _banners;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_banners);
}


/// Create a copy of BannersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BannersSuccessCopyWith<BannersSuccess> get copyWith => _$BannersSuccessCopyWithImpl<BannersSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BannersSuccess&&const DeepCollectionEquality().equals(other._banners, _banners));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_banners));

@override
String toString() {
  return 'BannersState.success(banners: $banners)';
}


}

/// @nodoc
abstract mixin class $BannersSuccessCopyWith<$Res> implements $BannersStateCopyWith<$Res> {
  factory $BannersSuccessCopyWith(BannersSuccess value, $Res Function(BannersSuccess) _then) = _$BannersSuccessCopyWithImpl;
@useResult
$Res call({
 List<BannerModel> banners
});




}
/// @nodoc
class _$BannersSuccessCopyWithImpl<$Res>
    implements $BannersSuccessCopyWith<$Res> {
  _$BannersSuccessCopyWithImpl(this._self, this._then);

  final BannersSuccess _self;
  final $Res Function(BannersSuccess) _then;

/// Create a copy of BannersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? banners = null,}) {
  return _then(BannersSuccess(
null == banners ? _self._banners : banners // ignore: cast_nullable_to_non_nullable
as List<BannerModel>,
  ));
}


}

/// @nodoc


class BannersError implements BannersState {
  const BannersError({required this.message});
  

 final  String message;

/// Create a copy of BannersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BannersErrorCopyWith<BannersError> get copyWith => _$BannersErrorCopyWithImpl<BannersError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BannersError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'BannersState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $BannersErrorCopyWith<$Res> implements $BannersStateCopyWith<$Res> {
  factory $BannersErrorCopyWith(BannersError value, $Res Function(BannersError) _then) = _$BannersErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$BannersErrorCopyWithImpl<$Res>
    implements $BannersErrorCopyWith<$Res> {
  _$BannersErrorCopyWithImpl(this._self, this._then);

  final BannersError _self;
  final $Res Function(BannersError) _then;

/// Create a copy of BannersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(BannersError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class BannersSaving implements BannersState {
  const BannersSaving();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BannersSaving);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BannersState.saving()';
}


}




/// @nodoc


class BannersSaved implements BannersState {
  const BannersSaved();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BannersSaved);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BannersState.saved()';
}


}




/// @nodoc


class BannersSaveError implements BannersState {
  const BannersSaveError({required this.message});
  

 final  String message;

/// Create a copy of BannersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BannersSaveErrorCopyWith<BannersSaveError> get copyWith => _$BannersSaveErrorCopyWithImpl<BannersSaveError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BannersSaveError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'BannersState.saveError(message: $message)';
}


}

/// @nodoc
abstract mixin class $BannersSaveErrorCopyWith<$Res> implements $BannersStateCopyWith<$Res> {
  factory $BannersSaveErrorCopyWith(BannersSaveError value, $Res Function(BannersSaveError) _then) = _$BannersSaveErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$BannersSaveErrorCopyWithImpl<$Res>
    implements $BannersSaveErrorCopyWith<$Res> {
  _$BannersSaveErrorCopyWithImpl(this._self, this._then);

  final BannersSaveError _self;
  final $Res Function(BannersSaveError) _then;

/// Create a copy of BannersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(BannersSaveError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
