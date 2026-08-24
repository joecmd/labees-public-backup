// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'coupons_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CouponsState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CouponsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CouponsState()';
}


}

/// @nodoc
class $CouponsStateCopyWith<$Res>  {
$CouponsStateCopyWith(CouponsState _, $Res Function(CouponsState) __);
}


/// Adds pattern-matching-related methods to [CouponsState].
extension CouponsStatePatterns on CouponsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( CouponsLoading value)?  loading,TResult Function( CouponsSuccess value)?  success,TResult Function( CouponsError value)?  error,TResult Function( CouponsSaving value)?  saving,TResult Function( CouponsSaved value)?  saved,TResult Function( CouponsSaveError value)?  saveError,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case CouponsLoading() when loading != null:
return loading(_that);case CouponsSuccess() when success != null:
return success(_that);case CouponsError() when error != null:
return error(_that);case CouponsSaving() when saving != null:
return saving(_that);case CouponsSaved() when saved != null:
return saved(_that);case CouponsSaveError() when saveError != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( CouponsLoading value)  loading,required TResult Function( CouponsSuccess value)  success,required TResult Function( CouponsError value)  error,required TResult Function( CouponsSaving value)  saving,required TResult Function( CouponsSaved value)  saved,required TResult Function( CouponsSaveError value)  saveError,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case CouponsLoading():
return loading(_that);case CouponsSuccess():
return success(_that);case CouponsError():
return error(_that);case CouponsSaving():
return saving(_that);case CouponsSaved():
return saved(_that);case CouponsSaveError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( CouponsLoading value)?  loading,TResult? Function( CouponsSuccess value)?  success,TResult? Function( CouponsError value)?  error,TResult? Function( CouponsSaving value)?  saving,TResult? Function( CouponsSaved value)?  saved,TResult? Function( CouponsSaveError value)?  saveError,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case CouponsLoading() when loading != null:
return loading(_that);case CouponsSuccess() when success != null:
return success(_that);case CouponsError() when error != null:
return error(_that);case CouponsSaving() when saving != null:
return saving(_that);case CouponsSaved() when saved != null:
return saved(_that);case CouponsSaveError() when saveError != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<CouponModel> coupons)?  success,TResult Function( String message)?  error,TResult Function()?  saving,TResult Function()?  saved,TResult Function( String message)?  saveError,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case CouponsLoading() when loading != null:
return loading();case CouponsSuccess() when success != null:
return success(_that.coupons);case CouponsError() when error != null:
return error(_that.message);case CouponsSaving() when saving != null:
return saving();case CouponsSaved() when saved != null:
return saved();case CouponsSaveError() when saveError != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<CouponModel> coupons)  success,required TResult Function( String message)  error,required TResult Function()  saving,required TResult Function()  saved,required TResult Function( String message)  saveError,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case CouponsLoading():
return loading();case CouponsSuccess():
return success(_that.coupons);case CouponsError():
return error(_that.message);case CouponsSaving():
return saving();case CouponsSaved():
return saved();case CouponsSaveError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<CouponModel> coupons)?  success,TResult? Function( String message)?  error,TResult? Function()?  saving,TResult? Function()?  saved,TResult? Function( String message)?  saveError,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case CouponsLoading() when loading != null:
return loading();case CouponsSuccess() when success != null:
return success(_that.coupons);case CouponsError() when error != null:
return error(_that.message);case CouponsSaving() when saving != null:
return saving();case CouponsSaved() when saved != null:
return saved();case CouponsSaveError() when saveError != null:
return saveError(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements CouponsState {
  const _Initial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CouponsState.initial()';
}


}




/// @nodoc


class CouponsLoading implements CouponsState {
  const CouponsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CouponsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CouponsState.loading()';
}


}




/// @nodoc


class CouponsSuccess implements CouponsState {
  const CouponsSuccess(final  List<CouponModel> coupons): _coupons = coupons;
  

 final  List<CouponModel> _coupons;
 List<CouponModel> get coupons {
  if (_coupons is EqualUnmodifiableListView) return _coupons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_coupons);
}


/// Create a copy of CouponsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CouponsSuccessCopyWith<CouponsSuccess> get copyWith => _$CouponsSuccessCopyWithImpl<CouponsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CouponsSuccess&&const DeepCollectionEquality().equals(other._coupons, _coupons));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_coupons));

@override
String toString() {
  return 'CouponsState.success(coupons: $coupons)';
}


}

/// @nodoc
abstract mixin class $CouponsSuccessCopyWith<$Res> implements $CouponsStateCopyWith<$Res> {
  factory $CouponsSuccessCopyWith(CouponsSuccess value, $Res Function(CouponsSuccess) _then) = _$CouponsSuccessCopyWithImpl;
@useResult
$Res call({
 List<CouponModel> coupons
});




}
/// @nodoc
class _$CouponsSuccessCopyWithImpl<$Res>
    implements $CouponsSuccessCopyWith<$Res> {
  _$CouponsSuccessCopyWithImpl(this._self, this._then);

  final CouponsSuccess _self;
  final $Res Function(CouponsSuccess) _then;

/// Create a copy of CouponsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? coupons = null,}) {
  return _then(CouponsSuccess(
null == coupons ? _self._coupons : coupons // ignore: cast_nullable_to_non_nullable
as List<CouponModel>,
  ));
}


}

/// @nodoc


class CouponsError implements CouponsState {
  const CouponsError({required this.message});
  

 final  String message;

/// Create a copy of CouponsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CouponsErrorCopyWith<CouponsError> get copyWith => _$CouponsErrorCopyWithImpl<CouponsError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CouponsError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'CouponsState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $CouponsErrorCopyWith<$Res> implements $CouponsStateCopyWith<$Res> {
  factory $CouponsErrorCopyWith(CouponsError value, $Res Function(CouponsError) _then) = _$CouponsErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$CouponsErrorCopyWithImpl<$Res>
    implements $CouponsErrorCopyWith<$Res> {
  _$CouponsErrorCopyWithImpl(this._self, this._then);

  final CouponsError _self;
  final $Res Function(CouponsError) _then;

/// Create a copy of CouponsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(CouponsError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CouponsSaving implements CouponsState {
  const CouponsSaving();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CouponsSaving);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CouponsState.saving()';
}


}




/// @nodoc


class CouponsSaved implements CouponsState {
  const CouponsSaved();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CouponsSaved);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CouponsState.saved()';
}


}




/// @nodoc


class CouponsSaveError implements CouponsState {
  const CouponsSaveError({required this.message});
  

 final  String message;

/// Create a copy of CouponsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CouponsSaveErrorCopyWith<CouponsSaveError> get copyWith => _$CouponsSaveErrorCopyWithImpl<CouponsSaveError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CouponsSaveError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'CouponsState.saveError(message: $message)';
}


}

/// @nodoc
abstract mixin class $CouponsSaveErrorCopyWith<$Res> implements $CouponsStateCopyWith<$Res> {
  factory $CouponsSaveErrorCopyWith(CouponsSaveError value, $Res Function(CouponsSaveError) _then) = _$CouponsSaveErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$CouponsSaveErrorCopyWithImpl<$Res>
    implements $CouponsSaveErrorCopyWith<$Res> {
  _$CouponsSaveErrorCopyWithImpl(this._self, this._then);

  final CouponsSaveError _self;
  final $Res Function(CouponsSaveError) _then;

/// Create a copy of CouponsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(CouponsSaveError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
