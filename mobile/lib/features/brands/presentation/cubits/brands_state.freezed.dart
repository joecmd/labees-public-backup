// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'brands_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BrandsState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BrandsState()';
}


}

/// @nodoc
class $BrandsStateCopyWith<$Res>  {
$BrandsStateCopyWith(BrandsState _, $Res Function(BrandsState) __);
}


/// Adds pattern-matching-related methods to [BrandsState].
extension BrandsStatePatterns on BrandsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( BrandsLoading value)?  brandsLoading,TResult Function( BrandsSuccess value)?  brandsSuccess,TResult Function( BrandsError value)?  brandsError,TResult Function( BrandProductsLoading value)?  brandProductsLoading,TResult Function( BrandProductsSuccess value)?  brandProductsSuccess,TResult Function( BrandProductsError value)?  brandProductsError,TResult Function( BrandCategoriesLoading value)?  brandCategoriesLoading,TResult Function( BrandCategoriesSuccess value)?  brandCategoriesSuccess,TResult Function( BrandCategoriesError value)?  brandCategoriesError,TResult Function( BrandCategoryProductsLoading value)?  brandCategoryProductsLoading,TResult Function( BrandCategoryProductsSuccess value)?  brandCategoryProductsSuccess,TResult Function( BrandCategoryProductsError value)?  brandCategoryProductsError,TResult Function( BrandsFollowLoading value)?  followLoading,TResult Function( BrandsFollowSuccess value)?  followSuccess,TResult Function( BrandsFollowError value)?  followError,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case BrandsLoading() when brandsLoading != null:
return brandsLoading(_that);case BrandsSuccess() when brandsSuccess != null:
return brandsSuccess(_that);case BrandsError() when brandsError != null:
return brandsError(_that);case BrandProductsLoading() when brandProductsLoading != null:
return brandProductsLoading(_that);case BrandProductsSuccess() when brandProductsSuccess != null:
return brandProductsSuccess(_that);case BrandProductsError() when brandProductsError != null:
return brandProductsError(_that);case BrandCategoriesLoading() when brandCategoriesLoading != null:
return brandCategoriesLoading(_that);case BrandCategoriesSuccess() when brandCategoriesSuccess != null:
return brandCategoriesSuccess(_that);case BrandCategoriesError() when brandCategoriesError != null:
return brandCategoriesError(_that);case BrandCategoryProductsLoading() when brandCategoryProductsLoading != null:
return brandCategoryProductsLoading(_that);case BrandCategoryProductsSuccess() when brandCategoryProductsSuccess != null:
return brandCategoryProductsSuccess(_that);case BrandCategoryProductsError() when brandCategoryProductsError != null:
return brandCategoryProductsError(_that);case BrandsFollowLoading() when followLoading != null:
return followLoading(_that);case BrandsFollowSuccess() when followSuccess != null:
return followSuccess(_that);case BrandsFollowError() when followError != null:
return followError(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( BrandsLoading value)  brandsLoading,required TResult Function( BrandsSuccess value)  brandsSuccess,required TResult Function( BrandsError value)  brandsError,required TResult Function( BrandProductsLoading value)  brandProductsLoading,required TResult Function( BrandProductsSuccess value)  brandProductsSuccess,required TResult Function( BrandProductsError value)  brandProductsError,required TResult Function( BrandCategoriesLoading value)  brandCategoriesLoading,required TResult Function( BrandCategoriesSuccess value)  brandCategoriesSuccess,required TResult Function( BrandCategoriesError value)  brandCategoriesError,required TResult Function( BrandCategoryProductsLoading value)  brandCategoryProductsLoading,required TResult Function( BrandCategoryProductsSuccess value)  brandCategoryProductsSuccess,required TResult Function( BrandCategoryProductsError value)  brandCategoryProductsError,required TResult Function( BrandsFollowLoading value)  followLoading,required TResult Function( BrandsFollowSuccess value)  followSuccess,required TResult Function( BrandsFollowError value)  followError,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case BrandsLoading():
return brandsLoading(_that);case BrandsSuccess():
return brandsSuccess(_that);case BrandsError():
return brandsError(_that);case BrandProductsLoading():
return brandProductsLoading(_that);case BrandProductsSuccess():
return brandProductsSuccess(_that);case BrandProductsError():
return brandProductsError(_that);case BrandCategoriesLoading():
return brandCategoriesLoading(_that);case BrandCategoriesSuccess():
return brandCategoriesSuccess(_that);case BrandCategoriesError():
return brandCategoriesError(_that);case BrandCategoryProductsLoading():
return brandCategoryProductsLoading(_that);case BrandCategoryProductsSuccess():
return brandCategoryProductsSuccess(_that);case BrandCategoryProductsError():
return brandCategoryProductsError(_that);case BrandsFollowLoading():
return followLoading(_that);case BrandsFollowSuccess():
return followSuccess(_that);case BrandsFollowError():
return followError(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( BrandsLoading value)?  brandsLoading,TResult? Function( BrandsSuccess value)?  brandsSuccess,TResult? Function( BrandsError value)?  brandsError,TResult? Function( BrandProductsLoading value)?  brandProductsLoading,TResult? Function( BrandProductsSuccess value)?  brandProductsSuccess,TResult? Function( BrandProductsError value)?  brandProductsError,TResult? Function( BrandCategoriesLoading value)?  brandCategoriesLoading,TResult? Function( BrandCategoriesSuccess value)?  brandCategoriesSuccess,TResult? Function( BrandCategoriesError value)?  brandCategoriesError,TResult? Function( BrandCategoryProductsLoading value)?  brandCategoryProductsLoading,TResult? Function( BrandCategoryProductsSuccess value)?  brandCategoryProductsSuccess,TResult? Function( BrandCategoryProductsError value)?  brandCategoryProductsError,TResult? Function( BrandsFollowLoading value)?  followLoading,TResult? Function( BrandsFollowSuccess value)?  followSuccess,TResult? Function( BrandsFollowError value)?  followError,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case BrandsLoading() when brandsLoading != null:
return brandsLoading(_that);case BrandsSuccess() when brandsSuccess != null:
return brandsSuccess(_that);case BrandsError() when brandsError != null:
return brandsError(_that);case BrandProductsLoading() when brandProductsLoading != null:
return brandProductsLoading(_that);case BrandProductsSuccess() when brandProductsSuccess != null:
return brandProductsSuccess(_that);case BrandProductsError() when brandProductsError != null:
return brandProductsError(_that);case BrandCategoriesLoading() when brandCategoriesLoading != null:
return brandCategoriesLoading(_that);case BrandCategoriesSuccess() when brandCategoriesSuccess != null:
return brandCategoriesSuccess(_that);case BrandCategoriesError() when brandCategoriesError != null:
return brandCategoriesError(_that);case BrandCategoryProductsLoading() when brandCategoryProductsLoading != null:
return brandCategoryProductsLoading(_that);case BrandCategoryProductsSuccess() when brandCategoryProductsSuccess != null:
return brandCategoryProductsSuccess(_that);case BrandCategoryProductsError() when brandCategoryProductsError != null:
return brandCategoryProductsError(_that);case BrandsFollowLoading() when followLoading != null:
return followLoading(_that);case BrandsFollowSuccess() when followSuccess != null:
return followSuccess(_that);case BrandsFollowError() when followError != null:
return followError(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  brandsLoading,TResult Function( AllBrandsResponseModel data)?  brandsSuccess,TResult Function( String message)?  brandsError,TResult Function( String brandId)?  brandProductsLoading,TResult Function( String brandId,  BrandProductsResponseModel data)?  brandProductsSuccess,TResult Function( String brandId,  String message)?  brandProductsError,TResult Function()?  brandCategoriesLoading,TResult Function( BrandCategoriesResponseModel data)?  brandCategoriesSuccess,TResult Function( String message)?  brandCategoriesError,TResult Function( String categoryId)?  brandCategoryProductsLoading,TResult Function( String categoryId,  BrandCategoryProductsResponseModel data)?  brandCategoryProductsSuccess,TResult Function( String categoryId,  String message)?  brandCategoryProductsError,TResult Function( String brandId)?  followLoading,TResult Function( String brandId,  bool isFollowing)?  followSuccess,TResult Function( String brandId,  String message)?  followError,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case BrandsLoading() when brandsLoading != null:
return brandsLoading();case BrandsSuccess() when brandsSuccess != null:
return brandsSuccess(_that.data);case BrandsError() when brandsError != null:
return brandsError(_that.message);case BrandProductsLoading() when brandProductsLoading != null:
return brandProductsLoading(_that.brandId);case BrandProductsSuccess() when brandProductsSuccess != null:
return brandProductsSuccess(_that.brandId,_that.data);case BrandProductsError() when brandProductsError != null:
return brandProductsError(_that.brandId,_that.message);case BrandCategoriesLoading() when brandCategoriesLoading != null:
return brandCategoriesLoading();case BrandCategoriesSuccess() when brandCategoriesSuccess != null:
return brandCategoriesSuccess(_that.data);case BrandCategoriesError() when brandCategoriesError != null:
return brandCategoriesError(_that.message);case BrandCategoryProductsLoading() when brandCategoryProductsLoading != null:
return brandCategoryProductsLoading(_that.categoryId);case BrandCategoryProductsSuccess() when brandCategoryProductsSuccess != null:
return brandCategoryProductsSuccess(_that.categoryId,_that.data);case BrandCategoryProductsError() when brandCategoryProductsError != null:
return brandCategoryProductsError(_that.categoryId,_that.message);case BrandsFollowLoading() when followLoading != null:
return followLoading(_that.brandId);case BrandsFollowSuccess() when followSuccess != null:
return followSuccess(_that.brandId,_that.isFollowing);case BrandsFollowError() when followError != null:
return followError(_that.brandId,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  brandsLoading,required TResult Function( AllBrandsResponseModel data)  brandsSuccess,required TResult Function( String message)  brandsError,required TResult Function( String brandId)  brandProductsLoading,required TResult Function( String brandId,  BrandProductsResponseModel data)  brandProductsSuccess,required TResult Function( String brandId,  String message)  brandProductsError,required TResult Function()  brandCategoriesLoading,required TResult Function( BrandCategoriesResponseModel data)  brandCategoriesSuccess,required TResult Function( String message)  brandCategoriesError,required TResult Function( String categoryId)  brandCategoryProductsLoading,required TResult Function( String categoryId,  BrandCategoryProductsResponseModel data)  brandCategoryProductsSuccess,required TResult Function( String categoryId,  String message)  brandCategoryProductsError,required TResult Function( String brandId)  followLoading,required TResult Function( String brandId,  bool isFollowing)  followSuccess,required TResult Function( String brandId,  String message)  followError,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case BrandsLoading():
return brandsLoading();case BrandsSuccess():
return brandsSuccess(_that.data);case BrandsError():
return brandsError(_that.message);case BrandProductsLoading():
return brandProductsLoading(_that.brandId);case BrandProductsSuccess():
return brandProductsSuccess(_that.brandId,_that.data);case BrandProductsError():
return brandProductsError(_that.brandId,_that.message);case BrandCategoriesLoading():
return brandCategoriesLoading();case BrandCategoriesSuccess():
return brandCategoriesSuccess(_that.data);case BrandCategoriesError():
return brandCategoriesError(_that.message);case BrandCategoryProductsLoading():
return brandCategoryProductsLoading(_that.categoryId);case BrandCategoryProductsSuccess():
return brandCategoryProductsSuccess(_that.categoryId,_that.data);case BrandCategoryProductsError():
return brandCategoryProductsError(_that.categoryId,_that.message);case BrandsFollowLoading():
return followLoading(_that.brandId);case BrandsFollowSuccess():
return followSuccess(_that.brandId,_that.isFollowing);case BrandsFollowError():
return followError(_that.brandId,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  brandsLoading,TResult? Function( AllBrandsResponseModel data)?  brandsSuccess,TResult? Function( String message)?  brandsError,TResult? Function( String brandId)?  brandProductsLoading,TResult? Function( String brandId,  BrandProductsResponseModel data)?  brandProductsSuccess,TResult? Function( String brandId,  String message)?  brandProductsError,TResult? Function()?  brandCategoriesLoading,TResult? Function( BrandCategoriesResponseModel data)?  brandCategoriesSuccess,TResult? Function( String message)?  brandCategoriesError,TResult? Function( String categoryId)?  brandCategoryProductsLoading,TResult? Function( String categoryId,  BrandCategoryProductsResponseModel data)?  brandCategoryProductsSuccess,TResult? Function( String categoryId,  String message)?  brandCategoryProductsError,TResult? Function( String brandId)?  followLoading,TResult? Function( String brandId,  bool isFollowing)?  followSuccess,TResult? Function( String brandId,  String message)?  followError,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case BrandsLoading() when brandsLoading != null:
return brandsLoading();case BrandsSuccess() when brandsSuccess != null:
return brandsSuccess(_that.data);case BrandsError() when brandsError != null:
return brandsError(_that.message);case BrandProductsLoading() when brandProductsLoading != null:
return brandProductsLoading(_that.brandId);case BrandProductsSuccess() when brandProductsSuccess != null:
return brandProductsSuccess(_that.brandId,_that.data);case BrandProductsError() when brandProductsError != null:
return brandProductsError(_that.brandId,_that.message);case BrandCategoriesLoading() when brandCategoriesLoading != null:
return brandCategoriesLoading();case BrandCategoriesSuccess() when brandCategoriesSuccess != null:
return brandCategoriesSuccess(_that.data);case BrandCategoriesError() when brandCategoriesError != null:
return brandCategoriesError(_that.message);case BrandCategoryProductsLoading() when brandCategoryProductsLoading != null:
return brandCategoryProductsLoading(_that.categoryId);case BrandCategoryProductsSuccess() when brandCategoryProductsSuccess != null:
return brandCategoryProductsSuccess(_that.categoryId,_that.data);case BrandCategoryProductsError() when brandCategoryProductsError != null:
return brandCategoryProductsError(_that.categoryId,_that.message);case BrandsFollowLoading() when followLoading != null:
return followLoading(_that.brandId);case BrandsFollowSuccess() when followSuccess != null:
return followSuccess(_that.brandId,_that.isFollowing);case BrandsFollowError() when followError != null:
return followError(_that.brandId,_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements BrandsState {
  const _Initial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BrandsState.initial()';
}


}




/// @nodoc


class BrandsLoading implements BrandsState {
  const BrandsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BrandsState.brandsLoading()';
}


}




/// @nodoc


class BrandsSuccess implements BrandsState {
  const BrandsSuccess(this.data);
  

 final  AllBrandsResponseModel data;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandsSuccessCopyWith<BrandsSuccess> get copyWith => _$BrandsSuccessCopyWithImpl<BrandsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandsSuccess&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode => Object.hash(runtimeType,data);

@override
String toString() {
  return 'BrandsState.brandsSuccess(data: $data)';
}


}

/// @nodoc
abstract mixin class $BrandsSuccessCopyWith<$Res> implements $BrandsStateCopyWith<$Res> {
  factory $BrandsSuccessCopyWith(BrandsSuccess value, $Res Function(BrandsSuccess) _then) = _$BrandsSuccessCopyWithImpl;
@useResult
$Res call({
 AllBrandsResponseModel data
});




}
/// @nodoc
class _$BrandsSuccessCopyWithImpl<$Res>
    implements $BrandsSuccessCopyWith<$Res> {
  _$BrandsSuccessCopyWithImpl(this._self, this._then);

  final BrandsSuccess _self;
  final $Res Function(BrandsSuccess) _then;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(BrandsSuccess(
null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as AllBrandsResponseModel,
  ));
}


}

/// @nodoc


class BrandsError implements BrandsState {
  const BrandsError(this.message);
  

 final  String message;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandsErrorCopyWith<BrandsError> get copyWith => _$BrandsErrorCopyWithImpl<BrandsError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandsError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'BrandsState.brandsError(message: $message)';
}


}

/// @nodoc
abstract mixin class $BrandsErrorCopyWith<$Res> implements $BrandsStateCopyWith<$Res> {
  factory $BrandsErrorCopyWith(BrandsError value, $Res Function(BrandsError) _then) = _$BrandsErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$BrandsErrorCopyWithImpl<$Res>
    implements $BrandsErrorCopyWith<$Res> {
  _$BrandsErrorCopyWithImpl(this._self, this._then);

  final BrandsError _self;
  final $Res Function(BrandsError) _then;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(BrandsError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class BrandProductsLoading implements BrandsState {
  const BrandProductsLoading(this.brandId);
  

 final  String brandId;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandProductsLoadingCopyWith<BrandProductsLoading> get copyWith => _$BrandProductsLoadingCopyWithImpl<BrandProductsLoading>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandProductsLoading&&(identical(other.brandId, brandId) || other.brandId == brandId));
}


@override
int get hashCode => Object.hash(runtimeType,brandId);

@override
String toString() {
  return 'BrandsState.brandProductsLoading(brandId: $brandId)';
}


}

/// @nodoc
abstract mixin class $BrandProductsLoadingCopyWith<$Res> implements $BrandsStateCopyWith<$Res> {
  factory $BrandProductsLoadingCopyWith(BrandProductsLoading value, $Res Function(BrandProductsLoading) _then) = _$BrandProductsLoadingCopyWithImpl;
@useResult
$Res call({
 String brandId
});




}
/// @nodoc
class _$BrandProductsLoadingCopyWithImpl<$Res>
    implements $BrandProductsLoadingCopyWith<$Res> {
  _$BrandProductsLoadingCopyWithImpl(this._self, this._then);

  final BrandProductsLoading _self;
  final $Res Function(BrandProductsLoading) _then;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? brandId = null,}) {
  return _then(BrandProductsLoading(
null == brandId ? _self.brandId : brandId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class BrandProductsSuccess implements BrandsState {
  const BrandProductsSuccess(this.brandId, this.data);
  

 final  String brandId;
 final  BrandProductsResponseModel data;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandProductsSuccessCopyWith<BrandProductsSuccess> get copyWith => _$BrandProductsSuccessCopyWithImpl<BrandProductsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandProductsSuccess&&(identical(other.brandId, brandId) || other.brandId == brandId)&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode => Object.hash(runtimeType,brandId,data);

@override
String toString() {
  return 'BrandsState.brandProductsSuccess(brandId: $brandId, data: $data)';
}


}

/// @nodoc
abstract mixin class $BrandProductsSuccessCopyWith<$Res> implements $BrandsStateCopyWith<$Res> {
  factory $BrandProductsSuccessCopyWith(BrandProductsSuccess value, $Res Function(BrandProductsSuccess) _then) = _$BrandProductsSuccessCopyWithImpl;
@useResult
$Res call({
 String brandId, BrandProductsResponseModel data
});




}
/// @nodoc
class _$BrandProductsSuccessCopyWithImpl<$Res>
    implements $BrandProductsSuccessCopyWith<$Res> {
  _$BrandProductsSuccessCopyWithImpl(this._self, this._then);

  final BrandProductsSuccess _self;
  final $Res Function(BrandProductsSuccess) _then;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? brandId = null,Object? data = null,}) {
  return _then(BrandProductsSuccess(
null == brandId ? _self.brandId : brandId // ignore: cast_nullable_to_non_nullable
as String,null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BrandProductsResponseModel,
  ));
}


}

/// @nodoc


class BrandProductsError implements BrandsState {
  const BrandProductsError(this.brandId, this.message);
  

 final  String brandId;
 final  String message;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandProductsErrorCopyWith<BrandProductsError> get copyWith => _$BrandProductsErrorCopyWithImpl<BrandProductsError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandProductsError&&(identical(other.brandId, brandId) || other.brandId == brandId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,brandId,message);

@override
String toString() {
  return 'BrandsState.brandProductsError(brandId: $brandId, message: $message)';
}


}

/// @nodoc
abstract mixin class $BrandProductsErrorCopyWith<$Res> implements $BrandsStateCopyWith<$Res> {
  factory $BrandProductsErrorCopyWith(BrandProductsError value, $Res Function(BrandProductsError) _then) = _$BrandProductsErrorCopyWithImpl;
@useResult
$Res call({
 String brandId, String message
});




}
/// @nodoc
class _$BrandProductsErrorCopyWithImpl<$Res>
    implements $BrandProductsErrorCopyWith<$Res> {
  _$BrandProductsErrorCopyWithImpl(this._self, this._then);

  final BrandProductsError _self;
  final $Res Function(BrandProductsError) _then;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? brandId = null,Object? message = null,}) {
  return _then(BrandProductsError(
null == brandId ? _self.brandId : brandId // ignore: cast_nullable_to_non_nullable
as String,null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class BrandCategoriesLoading implements BrandsState {
  const BrandCategoriesLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandCategoriesLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BrandsState.brandCategoriesLoading()';
}


}




/// @nodoc


class BrandCategoriesSuccess implements BrandsState {
  const BrandCategoriesSuccess(this.data);
  

 final  BrandCategoriesResponseModel data;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandCategoriesSuccessCopyWith<BrandCategoriesSuccess> get copyWith => _$BrandCategoriesSuccessCopyWithImpl<BrandCategoriesSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandCategoriesSuccess&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode => Object.hash(runtimeType,data);

@override
String toString() {
  return 'BrandsState.brandCategoriesSuccess(data: $data)';
}


}

/// @nodoc
abstract mixin class $BrandCategoriesSuccessCopyWith<$Res> implements $BrandsStateCopyWith<$Res> {
  factory $BrandCategoriesSuccessCopyWith(BrandCategoriesSuccess value, $Res Function(BrandCategoriesSuccess) _then) = _$BrandCategoriesSuccessCopyWithImpl;
@useResult
$Res call({
 BrandCategoriesResponseModel data
});




}
/// @nodoc
class _$BrandCategoriesSuccessCopyWithImpl<$Res>
    implements $BrandCategoriesSuccessCopyWith<$Res> {
  _$BrandCategoriesSuccessCopyWithImpl(this._self, this._then);

  final BrandCategoriesSuccess _self;
  final $Res Function(BrandCategoriesSuccess) _then;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(BrandCategoriesSuccess(
null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BrandCategoriesResponseModel,
  ));
}


}

/// @nodoc


class BrandCategoriesError implements BrandsState {
  const BrandCategoriesError(this.message);
  

 final  String message;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandCategoriesErrorCopyWith<BrandCategoriesError> get copyWith => _$BrandCategoriesErrorCopyWithImpl<BrandCategoriesError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandCategoriesError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'BrandsState.brandCategoriesError(message: $message)';
}


}

/// @nodoc
abstract mixin class $BrandCategoriesErrorCopyWith<$Res> implements $BrandsStateCopyWith<$Res> {
  factory $BrandCategoriesErrorCopyWith(BrandCategoriesError value, $Res Function(BrandCategoriesError) _then) = _$BrandCategoriesErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$BrandCategoriesErrorCopyWithImpl<$Res>
    implements $BrandCategoriesErrorCopyWith<$Res> {
  _$BrandCategoriesErrorCopyWithImpl(this._self, this._then);

  final BrandCategoriesError _self;
  final $Res Function(BrandCategoriesError) _then;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(BrandCategoriesError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class BrandCategoryProductsLoading implements BrandsState {
  const BrandCategoryProductsLoading(this.categoryId);
  

 final  String categoryId;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandCategoryProductsLoadingCopyWith<BrandCategoryProductsLoading> get copyWith => _$BrandCategoryProductsLoadingCopyWithImpl<BrandCategoryProductsLoading>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandCategoryProductsLoading&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId));
}


@override
int get hashCode => Object.hash(runtimeType,categoryId);

@override
String toString() {
  return 'BrandsState.brandCategoryProductsLoading(categoryId: $categoryId)';
}


}

/// @nodoc
abstract mixin class $BrandCategoryProductsLoadingCopyWith<$Res> implements $BrandsStateCopyWith<$Res> {
  factory $BrandCategoryProductsLoadingCopyWith(BrandCategoryProductsLoading value, $Res Function(BrandCategoryProductsLoading) _then) = _$BrandCategoryProductsLoadingCopyWithImpl;
@useResult
$Res call({
 String categoryId
});




}
/// @nodoc
class _$BrandCategoryProductsLoadingCopyWithImpl<$Res>
    implements $BrandCategoryProductsLoadingCopyWith<$Res> {
  _$BrandCategoryProductsLoadingCopyWithImpl(this._self, this._then);

  final BrandCategoryProductsLoading _self;
  final $Res Function(BrandCategoryProductsLoading) _then;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? categoryId = null,}) {
  return _then(BrandCategoryProductsLoading(
null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class BrandCategoryProductsSuccess implements BrandsState {
  const BrandCategoryProductsSuccess(this.categoryId, this.data);
  

 final  String categoryId;
 final  BrandCategoryProductsResponseModel data;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandCategoryProductsSuccessCopyWith<BrandCategoryProductsSuccess> get copyWith => _$BrandCategoryProductsSuccessCopyWithImpl<BrandCategoryProductsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandCategoryProductsSuccess&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode => Object.hash(runtimeType,categoryId,data);

@override
String toString() {
  return 'BrandsState.brandCategoryProductsSuccess(categoryId: $categoryId, data: $data)';
}


}

/// @nodoc
abstract mixin class $BrandCategoryProductsSuccessCopyWith<$Res> implements $BrandsStateCopyWith<$Res> {
  factory $BrandCategoryProductsSuccessCopyWith(BrandCategoryProductsSuccess value, $Res Function(BrandCategoryProductsSuccess) _then) = _$BrandCategoryProductsSuccessCopyWithImpl;
@useResult
$Res call({
 String categoryId, BrandCategoryProductsResponseModel data
});




}
/// @nodoc
class _$BrandCategoryProductsSuccessCopyWithImpl<$Res>
    implements $BrandCategoryProductsSuccessCopyWith<$Res> {
  _$BrandCategoryProductsSuccessCopyWithImpl(this._self, this._then);

  final BrandCategoryProductsSuccess _self;
  final $Res Function(BrandCategoryProductsSuccess) _then;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? categoryId = null,Object? data = null,}) {
  return _then(BrandCategoryProductsSuccess(
null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BrandCategoryProductsResponseModel,
  ));
}


}

/// @nodoc


class BrandCategoryProductsError implements BrandsState {
  const BrandCategoryProductsError(this.categoryId, this.message);
  

 final  String categoryId;
 final  String message;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandCategoryProductsErrorCopyWith<BrandCategoryProductsError> get copyWith => _$BrandCategoryProductsErrorCopyWithImpl<BrandCategoryProductsError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandCategoryProductsError&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,categoryId,message);

@override
String toString() {
  return 'BrandsState.brandCategoryProductsError(categoryId: $categoryId, message: $message)';
}


}

/// @nodoc
abstract mixin class $BrandCategoryProductsErrorCopyWith<$Res> implements $BrandsStateCopyWith<$Res> {
  factory $BrandCategoryProductsErrorCopyWith(BrandCategoryProductsError value, $Res Function(BrandCategoryProductsError) _then) = _$BrandCategoryProductsErrorCopyWithImpl;
@useResult
$Res call({
 String categoryId, String message
});




}
/// @nodoc
class _$BrandCategoryProductsErrorCopyWithImpl<$Res>
    implements $BrandCategoryProductsErrorCopyWith<$Res> {
  _$BrandCategoryProductsErrorCopyWithImpl(this._self, this._then);

  final BrandCategoryProductsError _self;
  final $Res Function(BrandCategoryProductsError) _then;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? categoryId = null,Object? message = null,}) {
  return _then(BrandCategoryProductsError(
null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class BrandsFollowLoading implements BrandsState {
  const BrandsFollowLoading(this.brandId);
  

 final  String brandId;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandsFollowLoadingCopyWith<BrandsFollowLoading> get copyWith => _$BrandsFollowLoadingCopyWithImpl<BrandsFollowLoading>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandsFollowLoading&&(identical(other.brandId, brandId) || other.brandId == brandId));
}


@override
int get hashCode => Object.hash(runtimeType,brandId);

@override
String toString() {
  return 'BrandsState.followLoading(brandId: $brandId)';
}


}

/// @nodoc
abstract mixin class $BrandsFollowLoadingCopyWith<$Res> implements $BrandsStateCopyWith<$Res> {
  factory $BrandsFollowLoadingCopyWith(BrandsFollowLoading value, $Res Function(BrandsFollowLoading) _then) = _$BrandsFollowLoadingCopyWithImpl;
@useResult
$Res call({
 String brandId
});




}
/// @nodoc
class _$BrandsFollowLoadingCopyWithImpl<$Res>
    implements $BrandsFollowLoadingCopyWith<$Res> {
  _$BrandsFollowLoadingCopyWithImpl(this._self, this._then);

  final BrandsFollowLoading _self;
  final $Res Function(BrandsFollowLoading) _then;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? brandId = null,}) {
  return _then(BrandsFollowLoading(
null == brandId ? _self.brandId : brandId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class BrandsFollowSuccess implements BrandsState {
  const BrandsFollowSuccess(this.brandId, this.isFollowing);
  

 final  String brandId;
 final  bool isFollowing;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandsFollowSuccessCopyWith<BrandsFollowSuccess> get copyWith => _$BrandsFollowSuccessCopyWithImpl<BrandsFollowSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandsFollowSuccess&&(identical(other.brandId, brandId) || other.brandId == brandId)&&(identical(other.isFollowing, isFollowing) || other.isFollowing == isFollowing));
}


@override
int get hashCode => Object.hash(runtimeType,brandId,isFollowing);

@override
String toString() {
  return 'BrandsState.followSuccess(brandId: $brandId, isFollowing: $isFollowing)';
}


}

/// @nodoc
abstract mixin class $BrandsFollowSuccessCopyWith<$Res> implements $BrandsStateCopyWith<$Res> {
  factory $BrandsFollowSuccessCopyWith(BrandsFollowSuccess value, $Res Function(BrandsFollowSuccess) _then) = _$BrandsFollowSuccessCopyWithImpl;
@useResult
$Res call({
 String brandId, bool isFollowing
});




}
/// @nodoc
class _$BrandsFollowSuccessCopyWithImpl<$Res>
    implements $BrandsFollowSuccessCopyWith<$Res> {
  _$BrandsFollowSuccessCopyWithImpl(this._self, this._then);

  final BrandsFollowSuccess _self;
  final $Res Function(BrandsFollowSuccess) _then;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? brandId = null,Object? isFollowing = null,}) {
  return _then(BrandsFollowSuccess(
null == brandId ? _self.brandId : brandId // ignore: cast_nullable_to_non_nullable
as String,null == isFollowing ? _self.isFollowing : isFollowing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class BrandsFollowError implements BrandsState {
  const BrandsFollowError(this.brandId, this.message);
  

 final  String brandId;
 final  String message;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandsFollowErrorCopyWith<BrandsFollowError> get copyWith => _$BrandsFollowErrorCopyWithImpl<BrandsFollowError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandsFollowError&&(identical(other.brandId, brandId) || other.brandId == brandId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,brandId,message);

@override
String toString() {
  return 'BrandsState.followError(brandId: $brandId, message: $message)';
}


}

/// @nodoc
abstract mixin class $BrandsFollowErrorCopyWith<$Res> implements $BrandsStateCopyWith<$Res> {
  factory $BrandsFollowErrorCopyWith(BrandsFollowError value, $Res Function(BrandsFollowError) _then) = _$BrandsFollowErrorCopyWithImpl;
@useResult
$Res call({
 String brandId, String message
});




}
/// @nodoc
class _$BrandsFollowErrorCopyWithImpl<$Res>
    implements $BrandsFollowErrorCopyWith<$Res> {
  _$BrandsFollowErrorCopyWithImpl(this._self, this._then);

  final BrandsFollowError _self;
  final $Res Function(BrandsFollowError) _then;

/// Create a copy of BrandsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? brandId = null,Object? message = null,}) {
  return _then(BrandsFollowError(
null == brandId ? _self.brandId : brandId // ignore: cast_nullable_to_non_nullable
as String,null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
