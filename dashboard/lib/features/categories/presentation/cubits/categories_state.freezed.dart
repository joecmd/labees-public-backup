// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'categories_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CategoriesState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoriesState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CategoriesState()';
}


}

/// @nodoc
class $CategoriesStateCopyWith<$Res>  {
$CategoriesStateCopyWith(CategoriesState _, $Res Function(CategoriesState) __);
}


/// Adds pattern-matching-related methods to [CategoriesState].
extension CategoriesStatePatterns on CategoriesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( CreateCategoryLoading value)?  createLoading,TResult Function( CreateCategorySuccess value)?  createSuccess,TResult Function( CreateCategoryError value)?  createError,TResult Function( UpdateCategoryLoading value)?  updateLoading,TResult Function( UpdateCategorySuccess value)?  updateSuccess,TResult Function( UpdateCategoryError value)?  updateError,TResult Function( DeleteCategoryLoading value)?  deleteLoading,TResult Function( DeleteCategorySuccess value)?  deleteSuccess,TResult Function( DeleteCategoryError value)?  deleteError,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case CreateCategoryLoading() when createLoading != null:
return createLoading(_that);case CreateCategorySuccess() when createSuccess != null:
return createSuccess(_that);case CreateCategoryError() when createError != null:
return createError(_that);case UpdateCategoryLoading() when updateLoading != null:
return updateLoading(_that);case UpdateCategorySuccess() when updateSuccess != null:
return updateSuccess(_that);case UpdateCategoryError() when updateError != null:
return updateError(_that);case DeleteCategoryLoading() when deleteLoading != null:
return deleteLoading(_that);case DeleteCategorySuccess() when deleteSuccess != null:
return deleteSuccess(_that);case DeleteCategoryError() when deleteError != null:
return deleteError(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( CreateCategoryLoading value)  createLoading,required TResult Function( CreateCategorySuccess value)  createSuccess,required TResult Function( CreateCategoryError value)  createError,required TResult Function( UpdateCategoryLoading value)  updateLoading,required TResult Function( UpdateCategorySuccess value)  updateSuccess,required TResult Function( UpdateCategoryError value)  updateError,required TResult Function( DeleteCategoryLoading value)  deleteLoading,required TResult Function( DeleteCategorySuccess value)  deleteSuccess,required TResult Function( DeleteCategoryError value)  deleteError,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case CreateCategoryLoading():
return createLoading(_that);case CreateCategorySuccess():
return createSuccess(_that);case CreateCategoryError():
return createError(_that);case UpdateCategoryLoading():
return updateLoading(_that);case UpdateCategorySuccess():
return updateSuccess(_that);case UpdateCategoryError():
return updateError(_that);case DeleteCategoryLoading():
return deleteLoading(_that);case DeleteCategorySuccess():
return deleteSuccess(_that);case DeleteCategoryError():
return deleteError(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( CreateCategoryLoading value)?  createLoading,TResult? Function( CreateCategorySuccess value)?  createSuccess,TResult? Function( CreateCategoryError value)?  createError,TResult? Function( UpdateCategoryLoading value)?  updateLoading,TResult? Function( UpdateCategorySuccess value)?  updateSuccess,TResult? Function( UpdateCategoryError value)?  updateError,TResult? Function( DeleteCategoryLoading value)?  deleteLoading,TResult? Function( DeleteCategorySuccess value)?  deleteSuccess,TResult? Function( DeleteCategoryError value)?  deleteError,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case CreateCategoryLoading() when createLoading != null:
return createLoading(_that);case CreateCategorySuccess() when createSuccess != null:
return createSuccess(_that);case CreateCategoryError() when createError != null:
return createError(_that);case UpdateCategoryLoading() when updateLoading != null:
return updateLoading(_that);case UpdateCategorySuccess() when updateSuccess != null:
return updateSuccess(_that);case UpdateCategoryError() when updateError != null:
return updateError(_that);case DeleteCategoryLoading() when deleteLoading != null:
return deleteLoading(_that);case DeleteCategorySuccess() when deleteSuccess != null:
return deleteSuccess(_that);case DeleteCategoryError() when deleteError != null:
return deleteError(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  createLoading,TResult Function()?  createSuccess,TResult Function( String message)?  createError,TResult Function()?  updateLoading,TResult Function()?  updateSuccess,TResult Function( String message)?  updateError,TResult Function()?  deleteLoading,TResult Function()?  deleteSuccess,TResult Function( String message)?  deleteError,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case CreateCategoryLoading() when createLoading != null:
return createLoading();case CreateCategorySuccess() when createSuccess != null:
return createSuccess();case CreateCategoryError() when createError != null:
return createError(_that.message);case UpdateCategoryLoading() when updateLoading != null:
return updateLoading();case UpdateCategorySuccess() when updateSuccess != null:
return updateSuccess();case UpdateCategoryError() when updateError != null:
return updateError(_that.message);case DeleteCategoryLoading() when deleteLoading != null:
return deleteLoading();case DeleteCategorySuccess() when deleteSuccess != null:
return deleteSuccess();case DeleteCategoryError() when deleteError != null:
return deleteError(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  createLoading,required TResult Function()  createSuccess,required TResult Function( String message)  createError,required TResult Function()  updateLoading,required TResult Function()  updateSuccess,required TResult Function( String message)  updateError,required TResult Function()  deleteLoading,required TResult Function()  deleteSuccess,required TResult Function( String message)  deleteError,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case CreateCategoryLoading():
return createLoading();case CreateCategorySuccess():
return createSuccess();case CreateCategoryError():
return createError(_that.message);case UpdateCategoryLoading():
return updateLoading();case UpdateCategorySuccess():
return updateSuccess();case UpdateCategoryError():
return updateError(_that.message);case DeleteCategoryLoading():
return deleteLoading();case DeleteCategorySuccess():
return deleteSuccess();case DeleteCategoryError():
return deleteError(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  createLoading,TResult? Function()?  createSuccess,TResult? Function( String message)?  createError,TResult? Function()?  updateLoading,TResult? Function()?  updateSuccess,TResult? Function( String message)?  updateError,TResult? Function()?  deleteLoading,TResult? Function()?  deleteSuccess,TResult? Function( String message)?  deleteError,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case CreateCategoryLoading() when createLoading != null:
return createLoading();case CreateCategorySuccess() when createSuccess != null:
return createSuccess();case CreateCategoryError() when createError != null:
return createError(_that.message);case UpdateCategoryLoading() when updateLoading != null:
return updateLoading();case UpdateCategorySuccess() when updateSuccess != null:
return updateSuccess();case UpdateCategoryError() when updateError != null:
return updateError(_that.message);case DeleteCategoryLoading() when deleteLoading != null:
return deleteLoading();case DeleteCategorySuccess() when deleteSuccess != null:
return deleteSuccess();case DeleteCategoryError() when deleteError != null:
return deleteError(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements CategoriesState {
  const _Initial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CategoriesState.initial()';
}


}




/// @nodoc


class CreateCategoryLoading implements CategoriesState {
  const CreateCategoryLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateCategoryLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CategoriesState.createLoading()';
}


}




/// @nodoc


class CreateCategorySuccess implements CategoriesState {
  const CreateCategorySuccess();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateCategorySuccess);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CategoriesState.createSuccess()';
}


}




/// @nodoc


class CreateCategoryError implements CategoriesState {
  const CreateCategoryError({required this.message});
  

 final  String message;

/// Create a copy of CategoriesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateCategoryErrorCopyWith<CreateCategoryError> get copyWith => _$CreateCategoryErrorCopyWithImpl<CreateCategoryError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateCategoryError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'CategoriesState.createError(message: $message)';
}


}

/// @nodoc
abstract mixin class $CreateCategoryErrorCopyWith<$Res> implements $CategoriesStateCopyWith<$Res> {
  factory $CreateCategoryErrorCopyWith(CreateCategoryError value, $Res Function(CreateCategoryError) _then) = _$CreateCategoryErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$CreateCategoryErrorCopyWithImpl<$Res>
    implements $CreateCategoryErrorCopyWith<$Res> {
  _$CreateCategoryErrorCopyWithImpl(this._self, this._then);

  final CreateCategoryError _self;
  final $Res Function(CreateCategoryError) _then;

/// Create a copy of CategoriesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(CreateCategoryError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class UpdateCategoryLoading implements CategoriesState {
  const UpdateCategoryLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateCategoryLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CategoriesState.updateLoading()';
}


}




/// @nodoc


class UpdateCategorySuccess implements CategoriesState {
  const UpdateCategorySuccess();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateCategorySuccess);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CategoriesState.updateSuccess()';
}


}




/// @nodoc


class UpdateCategoryError implements CategoriesState {
  const UpdateCategoryError({required this.message});
  

 final  String message;

/// Create a copy of CategoriesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateCategoryErrorCopyWith<UpdateCategoryError> get copyWith => _$UpdateCategoryErrorCopyWithImpl<UpdateCategoryError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateCategoryError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'CategoriesState.updateError(message: $message)';
}


}

/// @nodoc
abstract mixin class $UpdateCategoryErrorCopyWith<$Res> implements $CategoriesStateCopyWith<$Res> {
  factory $UpdateCategoryErrorCopyWith(UpdateCategoryError value, $Res Function(UpdateCategoryError) _then) = _$UpdateCategoryErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$UpdateCategoryErrorCopyWithImpl<$Res>
    implements $UpdateCategoryErrorCopyWith<$Res> {
  _$UpdateCategoryErrorCopyWithImpl(this._self, this._then);

  final UpdateCategoryError _self;
  final $Res Function(UpdateCategoryError) _then;

/// Create a copy of CategoriesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(UpdateCategoryError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class DeleteCategoryLoading implements CategoriesState {
  const DeleteCategoryLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteCategoryLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CategoriesState.deleteLoading()';
}


}




/// @nodoc


class DeleteCategorySuccess implements CategoriesState {
  const DeleteCategorySuccess();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteCategorySuccess);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CategoriesState.deleteSuccess()';
}


}




/// @nodoc


class DeleteCategoryError implements CategoriesState {
  const DeleteCategoryError({required this.message});
  

 final  String message;

/// Create a copy of CategoriesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteCategoryErrorCopyWith<DeleteCategoryError> get copyWith => _$DeleteCategoryErrorCopyWithImpl<DeleteCategoryError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteCategoryError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'CategoriesState.deleteError(message: $message)';
}


}

/// @nodoc
abstract mixin class $DeleteCategoryErrorCopyWith<$Res> implements $CategoriesStateCopyWith<$Res> {
  factory $DeleteCategoryErrorCopyWith(DeleteCategoryError value, $Res Function(DeleteCategoryError) _then) = _$DeleteCategoryErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$DeleteCategoryErrorCopyWithImpl<$Res>
    implements $DeleteCategoryErrorCopyWith<$Res> {
  _$DeleteCategoryErrorCopyWithImpl(this._self, this._then);

  final DeleteCategoryError _self;
  final $Res Function(DeleteCategoryError) _then;

/// Create a copy of CategoriesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(DeleteCategoryError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
