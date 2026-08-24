// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'store_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StoreState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'StoreState()';
}


}

/// @nodoc
class $StoreStateCopyWith<$Res>  {
$StoreStateCopyWith(StoreState _, $Res Function(StoreState) __);
}


/// Adds pattern-matching-related methods to [StoreState].
extension StoreStatePatterns on StoreState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( StoreProfileLoading value)?  profileLoading,TResult Function( StoreProfileSuccess value)?  profileSuccess,TResult Function( StoreProfileError value)?  profileError,TResult Function( StoreCategoriesLoading value)?  categoriesLoading,TResult Function( StoreCategoriesSuccess value)?  categoriesSuccess,TResult Function( StoreCategoriesError value)?  categoriesError,TResult Function( StoreSectionProductsLoading value)?  sectionProductsLoading,TResult Function( StoreSectionProductsSuccess value)?  sectionProductsSuccess,TResult Function( StoreSectionProductsError value)?  sectionProductsError,TResult Function( StorePlatformCategoriesLoading value)?  platformCategoriesLoading,TResult Function( StorePlatformCategoriesSuccess value)?  platformCategoriesSuccess,TResult Function( StorePlatformCategoriesError value)?  platformCategoriesError,TResult Function( StoreAddSectionLoading value)?  addSectionLoading,TResult Function( StoreAddSectionSuccess value)?  addSectionSuccess,TResult Function( StoreAddSectionError value)?  addSectionError,TResult Function( StoreRemoveSectionLoading value)?  removeSectionLoading,TResult Function( StoreRemoveSectionSuccess value)?  removeSectionSuccess,TResult Function( StoreRemoveSectionError value)?  removeSectionError,TResult Function( StoreUpdateLoading value)?  updateLoading,TResult Function( StoreUpdateSuccess value)?  updateSuccess,TResult Function( StoreUpdateError value)?  updateError,TResult Function( StorePayoutLoading value)?  payoutLoading,TResult Function( StorePayoutSuccess value)?  payoutSuccess,TResult Function( StorePayoutError value)?  payoutError,TResult Function( StorePayoutSaveLoading value)?  payoutSaveLoading,TResult Function( StorePayoutSaveSuccess value)?  payoutSaveSuccess,TResult Function( StorePayoutSaveError value)?  payoutSaveError,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case StoreProfileLoading() when profileLoading != null:
return profileLoading(_that);case StoreProfileSuccess() when profileSuccess != null:
return profileSuccess(_that);case StoreProfileError() when profileError != null:
return profileError(_that);case StoreCategoriesLoading() when categoriesLoading != null:
return categoriesLoading(_that);case StoreCategoriesSuccess() when categoriesSuccess != null:
return categoriesSuccess(_that);case StoreCategoriesError() when categoriesError != null:
return categoriesError(_that);case StoreSectionProductsLoading() when sectionProductsLoading != null:
return sectionProductsLoading(_that);case StoreSectionProductsSuccess() when sectionProductsSuccess != null:
return sectionProductsSuccess(_that);case StoreSectionProductsError() when sectionProductsError != null:
return sectionProductsError(_that);case StorePlatformCategoriesLoading() when platformCategoriesLoading != null:
return platformCategoriesLoading(_that);case StorePlatformCategoriesSuccess() when platformCategoriesSuccess != null:
return platformCategoriesSuccess(_that);case StorePlatformCategoriesError() when platformCategoriesError != null:
return platformCategoriesError(_that);case StoreAddSectionLoading() when addSectionLoading != null:
return addSectionLoading(_that);case StoreAddSectionSuccess() when addSectionSuccess != null:
return addSectionSuccess(_that);case StoreAddSectionError() when addSectionError != null:
return addSectionError(_that);case StoreRemoveSectionLoading() when removeSectionLoading != null:
return removeSectionLoading(_that);case StoreRemoveSectionSuccess() when removeSectionSuccess != null:
return removeSectionSuccess(_that);case StoreRemoveSectionError() when removeSectionError != null:
return removeSectionError(_that);case StoreUpdateLoading() when updateLoading != null:
return updateLoading(_that);case StoreUpdateSuccess() when updateSuccess != null:
return updateSuccess(_that);case StoreUpdateError() when updateError != null:
return updateError(_that);case StorePayoutLoading() when payoutLoading != null:
return payoutLoading(_that);case StorePayoutSuccess() when payoutSuccess != null:
return payoutSuccess(_that);case StorePayoutError() when payoutError != null:
return payoutError(_that);case StorePayoutSaveLoading() when payoutSaveLoading != null:
return payoutSaveLoading(_that);case StorePayoutSaveSuccess() when payoutSaveSuccess != null:
return payoutSaveSuccess(_that);case StorePayoutSaveError() when payoutSaveError != null:
return payoutSaveError(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( StoreProfileLoading value)  profileLoading,required TResult Function( StoreProfileSuccess value)  profileSuccess,required TResult Function( StoreProfileError value)  profileError,required TResult Function( StoreCategoriesLoading value)  categoriesLoading,required TResult Function( StoreCategoriesSuccess value)  categoriesSuccess,required TResult Function( StoreCategoriesError value)  categoriesError,required TResult Function( StoreSectionProductsLoading value)  sectionProductsLoading,required TResult Function( StoreSectionProductsSuccess value)  sectionProductsSuccess,required TResult Function( StoreSectionProductsError value)  sectionProductsError,required TResult Function( StorePlatformCategoriesLoading value)  platformCategoriesLoading,required TResult Function( StorePlatformCategoriesSuccess value)  platformCategoriesSuccess,required TResult Function( StorePlatformCategoriesError value)  platformCategoriesError,required TResult Function( StoreAddSectionLoading value)  addSectionLoading,required TResult Function( StoreAddSectionSuccess value)  addSectionSuccess,required TResult Function( StoreAddSectionError value)  addSectionError,required TResult Function( StoreRemoveSectionLoading value)  removeSectionLoading,required TResult Function( StoreRemoveSectionSuccess value)  removeSectionSuccess,required TResult Function( StoreRemoveSectionError value)  removeSectionError,required TResult Function( StoreUpdateLoading value)  updateLoading,required TResult Function( StoreUpdateSuccess value)  updateSuccess,required TResult Function( StoreUpdateError value)  updateError,required TResult Function( StorePayoutLoading value)  payoutLoading,required TResult Function( StorePayoutSuccess value)  payoutSuccess,required TResult Function( StorePayoutError value)  payoutError,required TResult Function( StorePayoutSaveLoading value)  payoutSaveLoading,required TResult Function( StorePayoutSaveSuccess value)  payoutSaveSuccess,required TResult Function( StorePayoutSaveError value)  payoutSaveError,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case StoreProfileLoading():
return profileLoading(_that);case StoreProfileSuccess():
return profileSuccess(_that);case StoreProfileError():
return profileError(_that);case StoreCategoriesLoading():
return categoriesLoading(_that);case StoreCategoriesSuccess():
return categoriesSuccess(_that);case StoreCategoriesError():
return categoriesError(_that);case StoreSectionProductsLoading():
return sectionProductsLoading(_that);case StoreSectionProductsSuccess():
return sectionProductsSuccess(_that);case StoreSectionProductsError():
return sectionProductsError(_that);case StorePlatformCategoriesLoading():
return platformCategoriesLoading(_that);case StorePlatformCategoriesSuccess():
return platformCategoriesSuccess(_that);case StorePlatformCategoriesError():
return platformCategoriesError(_that);case StoreAddSectionLoading():
return addSectionLoading(_that);case StoreAddSectionSuccess():
return addSectionSuccess(_that);case StoreAddSectionError():
return addSectionError(_that);case StoreRemoveSectionLoading():
return removeSectionLoading(_that);case StoreRemoveSectionSuccess():
return removeSectionSuccess(_that);case StoreRemoveSectionError():
return removeSectionError(_that);case StoreUpdateLoading():
return updateLoading(_that);case StoreUpdateSuccess():
return updateSuccess(_that);case StoreUpdateError():
return updateError(_that);case StorePayoutLoading():
return payoutLoading(_that);case StorePayoutSuccess():
return payoutSuccess(_that);case StorePayoutError():
return payoutError(_that);case StorePayoutSaveLoading():
return payoutSaveLoading(_that);case StorePayoutSaveSuccess():
return payoutSaveSuccess(_that);case StorePayoutSaveError():
return payoutSaveError(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( StoreProfileLoading value)?  profileLoading,TResult? Function( StoreProfileSuccess value)?  profileSuccess,TResult? Function( StoreProfileError value)?  profileError,TResult? Function( StoreCategoriesLoading value)?  categoriesLoading,TResult? Function( StoreCategoriesSuccess value)?  categoriesSuccess,TResult? Function( StoreCategoriesError value)?  categoriesError,TResult? Function( StoreSectionProductsLoading value)?  sectionProductsLoading,TResult? Function( StoreSectionProductsSuccess value)?  sectionProductsSuccess,TResult? Function( StoreSectionProductsError value)?  sectionProductsError,TResult? Function( StorePlatformCategoriesLoading value)?  platformCategoriesLoading,TResult? Function( StorePlatformCategoriesSuccess value)?  platformCategoriesSuccess,TResult? Function( StorePlatformCategoriesError value)?  platformCategoriesError,TResult? Function( StoreAddSectionLoading value)?  addSectionLoading,TResult? Function( StoreAddSectionSuccess value)?  addSectionSuccess,TResult? Function( StoreAddSectionError value)?  addSectionError,TResult? Function( StoreRemoveSectionLoading value)?  removeSectionLoading,TResult? Function( StoreRemoveSectionSuccess value)?  removeSectionSuccess,TResult? Function( StoreRemoveSectionError value)?  removeSectionError,TResult? Function( StoreUpdateLoading value)?  updateLoading,TResult? Function( StoreUpdateSuccess value)?  updateSuccess,TResult? Function( StoreUpdateError value)?  updateError,TResult? Function( StorePayoutLoading value)?  payoutLoading,TResult? Function( StorePayoutSuccess value)?  payoutSuccess,TResult? Function( StorePayoutError value)?  payoutError,TResult? Function( StorePayoutSaveLoading value)?  payoutSaveLoading,TResult? Function( StorePayoutSaveSuccess value)?  payoutSaveSuccess,TResult? Function( StorePayoutSaveError value)?  payoutSaveError,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case StoreProfileLoading() when profileLoading != null:
return profileLoading(_that);case StoreProfileSuccess() when profileSuccess != null:
return profileSuccess(_that);case StoreProfileError() when profileError != null:
return profileError(_that);case StoreCategoriesLoading() when categoriesLoading != null:
return categoriesLoading(_that);case StoreCategoriesSuccess() when categoriesSuccess != null:
return categoriesSuccess(_that);case StoreCategoriesError() when categoriesError != null:
return categoriesError(_that);case StoreSectionProductsLoading() when sectionProductsLoading != null:
return sectionProductsLoading(_that);case StoreSectionProductsSuccess() when sectionProductsSuccess != null:
return sectionProductsSuccess(_that);case StoreSectionProductsError() when sectionProductsError != null:
return sectionProductsError(_that);case StorePlatformCategoriesLoading() when platformCategoriesLoading != null:
return platformCategoriesLoading(_that);case StorePlatformCategoriesSuccess() when platformCategoriesSuccess != null:
return platformCategoriesSuccess(_that);case StorePlatformCategoriesError() when platformCategoriesError != null:
return platformCategoriesError(_that);case StoreAddSectionLoading() when addSectionLoading != null:
return addSectionLoading(_that);case StoreAddSectionSuccess() when addSectionSuccess != null:
return addSectionSuccess(_that);case StoreAddSectionError() when addSectionError != null:
return addSectionError(_that);case StoreRemoveSectionLoading() when removeSectionLoading != null:
return removeSectionLoading(_that);case StoreRemoveSectionSuccess() when removeSectionSuccess != null:
return removeSectionSuccess(_that);case StoreRemoveSectionError() when removeSectionError != null:
return removeSectionError(_that);case StoreUpdateLoading() when updateLoading != null:
return updateLoading(_that);case StoreUpdateSuccess() when updateSuccess != null:
return updateSuccess(_that);case StoreUpdateError() when updateError != null:
return updateError(_that);case StorePayoutLoading() when payoutLoading != null:
return payoutLoading(_that);case StorePayoutSuccess() when payoutSuccess != null:
return payoutSuccess(_that);case StorePayoutError() when payoutError != null:
return payoutError(_that);case StorePayoutSaveLoading() when payoutSaveLoading != null:
return payoutSaveLoading(_that);case StorePayoutSaveSuccess() when payoutSaveSuccess != null:
return payoutSaveSuccess(_that);case StorePayoutSaveError() when payoutSaveError != null:
return payoutSaveError(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  profileLoading,TResult Function( BrandDetailModel brand)?  profileSuccess,TResult Function( String message)?  profileError,TResult Function()?  categoriesLoading,TResult Function( List<BrandCategoryModel> categories)?  categoriesSuccess,TResult Function( String message)?  categoriesError,TResult Function()?  sectionProductsLoading,TResult Function( List<ProductListItem> products)?  sectionProductsSuccess,TResult Function( String message)?  sectionProductsError,TResult Function()?  platformCategoriesLoading,TResult Function( List<CategoryModel> categories)?  platformCategoriesSuccess,TResult Function( String message)?  platformCategoriesError,TResult Function()?  addSectionLoading,TResult Function()?  addSectionSuccess,TResult Function( String message)?  addSectionError,TResult Function()?  removeSectionLoading,TResult Function( String categoryId)?  removeSectionSuccess,TResult Function( String message)?  removeSectionError,TResult Function()?  updateLoading,TResult Function()?  updateSuccess,TResult Function( String message,  int? statusCode)?  updateError,TResult Function()?  payoutLoading,TResult Function( BrandPayoutDetailsModel? details)?  payoutSuccess,TResult Function( String message)?  payoutError,TResult Function()?  payoutSaveLoading,TResult Function( BrandPayoutDetailsModel details)?  payoutSaveSuccess,TResult Function( String message)?  payoutSaveError,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case StoreProfileLoading() when profileLoading != null:
return profileLoading();case StoreProfileSuccess() when profileSuccess != null:
return profileSuccess(_that.brand);case StoreProfileError() when profileError != null:
return profileError(_that.message);case StoreCategoriesLoading() when categoriesLoading != null:
return categoriesLoading();case StoreCategoriesSuccess() when categoriesSuccess != null:
return categoriesSuccess(_that.categories);case StoreCategoriesError() when categoriesError != null:
return categoriesError(_that.message);case StoreSectionProductsLoading() when sectionProductsLoading != null:
return sectionProductsLoading();case StoreSectionProductsSuccess() when sectionProductsSuccess != null:
return sectionProductsSuccess(_that.products);case StoreSectionProductsError() when sectionProductsError != null:
return sectionProductsError(_that.message);case StorePlatformCategoriesLoading() when platformCategoriesLoading != null:
return platformCategoriesLoading();case StorePlatformCategoriesSuccess() when platformCategoriesSuccess != null:
return platformCategoriesSuccess(_that.categories);case StorePlatformCategoriesError() when platformCategoriesError != null:
return platformCategoriesError(_that.message);case StoreAddSectionLoading() when addSectionLoading != null:
return addSectionLoading();case StoreAddSectionSuccess() when addSectionSuccess != null:
return addSectionSuccess();case StoreAddSectionError() when addSectionError != null:
return addSectionError(_that.message);case StoreRemoveSectionLoading() when removeSectionLoading != null:
return removeSectionLoading();case StoreRemoveSectionSuccess() when removeSectionSuccess != null:
return removeSectionSuccess(_that.categoryId);case StoreRemoveSectionError() when removeSectionError != null:
return removeSectionError(_that.message);case StoreUpdateLoading() when updateLoading != null:
return updateLoading();case StoreUpdateSuccess() when updateSuccess != null:
return updateSuccess();case StoreUpdateError() when updateError != null:
return updateError(_that.message,_that.statusCode);case StorePayoutLoading() when payoutLoading != null:
return payoutLoading();case StorePayoutSuccess() when payoutSuccess != null:
return payoutSuccess(_that.details);case StorePayoutError() when payoutError != null:
return payoutError(_that.message);case StorePayoutSaveLoading() when payoutSaveLoading != null:
return payoutSaveLoading();case StorePayoutSaveSuccess() when payoutSaveSuccess != null:
return payoutSaveSuccess(_that.details);case StorePayoutSaveError() when payoutSaveError != null:
return payoutSaveError(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  profileLoading,required TResult Function( BrandDetailModel brand)  profileSuccess,required TResult Function( String message)  profileError,required TResult Function()  categoriesLoading,required TResult Function( List<BrandCategoryModel> categories)  categoriesSuccess,required TResult Function( String message)  categoriesError,required TResult Function()  sectionProductsLoading,required TResult Function( List<ProductListItem> products)  sectionProductsSuccess,required TResult Function( String message)  sectionProductsError,required TResult Function()  platformCategoriesLoading,required TResult Function( List<CategoryModel> categories)  platformCategoriesSuccess,required TResult Function( String message)  platformCategoriesError,required TResult Function()  addSectionLoading,required TResult Function()  addSectionSuccess,required TResult Function( String message)  addSectionError,required TResult Function()  removeSectionLoading,required TResult Function( String categoryId)  removeSectionSuccess,required TResult Function( String message)  removeSectionError,required TResult Function()  updateLoading,required TResult Function()  updateSuccess,required TResult Function( String message,  int? statusCode)  updateError,required TResult Function()  payoutLoading,required TResult Function( BrandPayoutDetailsModel? details)  payoutSuccess,required TResult Function( String message)  payoutError,required TResult Function()  payoutSaveLoading,required TResult Function( BrandPayoutDetailsModel details)  payoutSaveSuccess,required TResult Function( String message)  payoutSaveError,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case StoreProfileLoading():
return profileLoading();case StoreProfileSuccess():
return profileSuccess(_that.brand);case StoreProfileError():
return profileError(_that.message);case StoreCategoriesLoading():
return categoriesLoading();case StoreCategoriesSuccess():
return categoriesSuccess(_that.categories);case StoreCategoriesError():
return categoriesError(_that.message);case StoreSectionProductsLoading():
return sectionProductsLoading();case StoreSectionProductsSuccess():
return sectionProductsSuccess(_that.products);case StoreSectionProductsError():
return sectionProductsError(_that.message);case StorePlatformCategoriesLoading():
return platformCategoriesLoading();case StorePlatformCategoriesSuccess():
return platformCategoriesSuccess(_that.categories);case StorePlatformCategoriesError():
return platformCategoriesError(_that.message);case StoreAddSectionLoading():
return addSectionLoading();case StoreAddSectionSuccess():
return addSectionSuccess();case StoreAddSectionError():
return addSectionError(_that.message);case StoreRemoveSectionLoading():
return removeSectionLoading();case StoreRemoveSectionSuccess():
return removeSectionSuccess(_that.categoryId);case StoreRemoveSectionError():
return removeSectionError(_that.message);case StoreUpdateLoading():
return updateLoading();case StoreUpdateSuccess():
return updateSuccess();case StoreUpdateError():
return updateError(_that.message,_that.statusCode);case StorePayoutLoading():
return payoutLoading();case StorePayoutSuccess():
return payoutSuccess(_that.details);case StorePayoutError():
return payoutError(_that.message);case StorePayoutSaveLoading():
return payoutSaveLoading();case StorePayoutSaveSuccess():
return payoutSaveSuccess(_that.details);case StorePayoutSaveError():
return payoutSaveError(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  profileLoading,TResult? Function( BrandDetailModel brand)?  profileSuccess,TResult? Function( String message)?  profileError,TResult? Function()?  categoriesLoading,TResult? Function( List<BrandCategoryModel> categories)?  categoriesSuccess,TResult? Function( String message)?  categoriesError,TResult? Function()?  sectionProductsLoading,TResult? Function( List<ProductListItem> products)?  sectionProductsSuccess,TResult? Function( String message)?  sectionProductsError,TResult? Function()?  platformCategoriesLoading,TResult? Function( List<CategoryModel> categories)?  platformCategoriesSuccess,TResult? Function( String message)?  platformCategoriesError,TResult? Function()?  addSectionLoading,TResult? Function()?  addSectionSuccess,TResult? Function( String message)?  addSectionError,TResult? Function()?  removeSectionLoading,TResult? Function( String categoryId)?  removeSectionSuccess,TResult? Function( String message)?  removeSectionError,TResult? Function()?  updateLoading,TResult? Function()?  updateSuccess,TResult? Function( String message,  int? statusCode)?  updateError,TResult? Function()?  payoutLoading,TResult? Function( BrandPayoutDetailsModel? details)?  payoutSuccess,TResult? Function( String message)?  payoutError,TResult? Function()?  payoutSaveLoading,TResult? Function( BrandPayoutDetailsModel details)?  payoutSaveSuccess,TResult? Function( String message)?  payoutSaveError,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case StoreProfileLoading() when profileLoading != null:
return profileLoading();case StoreProfileSuccess() when profileSuccess != null:
return profileSuccess(_that.brand);case StoreProfileError() when profileError != null:
return profileError(_that.message);case StoreCategoriesLoading() when categoriesLoading != null:
return categoriesLoading();case StoreCategoriesSuccess() when categoriesSuccess != null:
return categoriesSuccess(_that.categories);case StoreCategoriesError() when categoriesError != null:
return categoriesError(_that.message);case StoreSectionProductsLoading() when sectionProductsLoading != null:
return sectionProductsLoading();case StoreSectionProductsSuccess() when sectionProductsSuccess != null:
return sectionProductsSuccess(_that.products);case StoreSectionProductsError() when sectionProductsError != null:
return sectionProductsError(_that.message);case StorePlatformCategoriesLoading() when platformCategoriesLoading != null:
return platformCategoriesLoading();case StorePlatformCategoriesSuccess() when platformCategoriesSuccess != null:
return platformCategoriesSuccess(_that.categories);case StorePlatformCategoriesError() when platformCategoriesError != null:
return platformCategoriesError(_that.message);case StoreAddSectionLoading() when addSectionLoading != null:
return addSectionLoading();case StoreAddSectionSuccess() when addSectionSuccess != null:
return addSectionSuccess();case StoreAddSectionError() when addSectionError != null:
return addSectionError(_that.message);case StoreRemoveSectionLoading() when removeSectionLoading != null:
return removeSectionLoading();case StoreRemoveSectionSuccess() when removeSectionSuccess != null:
return removeSectionSuccess(_that.categoryId);case StoreRemoveSectionError() when removeSectionError != null:
return removeSectionError(_that.message);case StoreUpdateLoading() when updateLoading != null:
return updateLoading();case StoreUpdateSuccess() when updateSuccess != null:
return updateSuccess();case StoreUpdateError() when updateError != null:
return updateError(_that.message,_that.statusCode);case StorePayoutLoading() when payoutLoading != null:
return payoutLoading();case StorePayoutSuccess() when payoutSuccess != null:
return payoutSuccess(_that.details);case StorePayoutError() when payoutError != null:
return payoutError(_that.message);case StorePayoutSaveLoading() when payoutSaveLoading != null:
return payoutSaveLoading();case StorePayoutSaveSuccess() when payoutSaveSuccess != null:
return payoutSaveSuccess(_that.details);case StorePayoutSaveError() when payoutSaveError != null:
return payoutSaveError(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements StoreState {
  const _Initial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'StoreState.initial()';
}


}




/// @nodoc


class StoreProfileLoading implements StoreState {
  const StoreProfileLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreProfileLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'StoreState.profileLoading()';
}


}




/// @nodoc


class StoreProfileSuccess implements StoreState {
  const StoreProfileSuccess(this.brand);
  

 final  BrandDetailModel brand;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreProfileSuccessCopyWith<StoreProfileSuccess> get copyWith => _$StoreProfileSuccessCopyWithImpl<StoreProfileSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreProfileSuccess&&(identical(other.brand, brand) || other.brand == brand));
}


@override
int get hashCode => Object.hash(runtimeType,brand);

@override
String toString() {
  return 'StoreState.profileSuccess(brand: $brand)';
}


}

/// @nodoc
abstract mixin class $StoreProfileSuccessCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory $StoreProfileSuccessCopyWith(StoreProfileSuccess value, $Res Function(StoreProfileSuccess) _then) = _$StoreProfileSuccessCopyWithImpl;
@useResult
$Res call({
 BrandDetailModel brand
});




}
/// @nodoc
class _$StoreProfileSuccessCopyWithImpl<$Res>
    implements $StoreProfileSuccessCopyWith<$Res> {
  _$StoreProfileSuccessCopyWithImpl(this._self, this._then);

  final StoreProfileSuccess _self;
  final $Res Function(StoreProfileSuccess) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? brand = null,}) {
  return _then(StoreProfileSuccess(
null == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as BrandDetailModel,
  ));
}


}

/// @nodoc


class StoreProfileError implements StoreState {
  const StoreProfileError({required this.message});
  

 final  String message;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreProfileErrorCopyWith<StoreProfileError> get copyWith => _$StoreProfileErrorCopyWithImpl<StoreProfileError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreProfileError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'StoreState.profileError(message: $message)';
}


}

/// @nodoc
abstract mixin class $StoreProfileErrorCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory $StoreProfileErrorCopyWith(StoreProfileError value, $Res Function(StoreProfileError) _then) = _$StoreProfileErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$StoreProfileErrorCopyWithImpl<$Res>
    implements $StoreProfileErrorCopyWith<$Res> {
  _$StoreProfileErrorCopyWithImpl(this._self, this._then);

  final StoreProfileError _self;
  final $Res Function(StoreProfileError) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(StoreProfileError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class StoreCategoriesLoading implements StoreState {
  const StoreCategoriesLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreCategoriesLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'StoreState.categoriesLoading()';
}


}




/// @nodoc


class StoreCategoriesSuccess implements StoreState {
  const StoreCategoriesSuccess(final  List<BrandCategoryModel> categories): _categories = categories;
  

 final  List<BrandCategoryModel> _categories;
 List<BrandCategoryModel> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreCategoriesSuccessCopyWith<StoreCategoriesSuccess> get copyWith => _$StoreCategoriesSuccessCopyWithImpl<StoreCategoriesSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreCategoriesSuccess&&const DeepCollectionEquality().equals(other._categories, _categories));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_categories));

@override
String toString() {
  return 'StoreState.categoriesSuccess(categories: $categories)';
}


}

/// @nodoc
abstract mixin class $StoreCategoriesSuccessCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory $StoreCategoriesSuccessCopyWith(StoreCategoriesSuccess value, $Res Function(StoreCategoriesSuccess) _then) = _$StoreCategoriesSuccessCopyWithImpl;
@useResult
$Res call({
 List<BrandCategoryModel> categories
});




}
/// @nodoc
class _$StoreCategoriesSuccessCopyWithImpl<$Res>
    implements $StoreCategoriesSuccessCopyWith<$Res> {
  _$StoreCategoriesSuccessCopyWithImpl(this._self, this._then);

  final StoreCategoriesSuccess _self;
  final $Res Function(StoreCategoriesSuccess) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? categories = null,}) {
  return _then(StoreCategoriesSuccess(
null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<BrandCategoryModel>,
  ));
}


}

/// @nodoc


class StoreCategoriesError implements StoreState {
  const StoreCategoriesError({required this.message});
  

 final  String message;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreCategoriesErrorCopyWith<StoreCategoriesError> get copyWith => _$StoreCategoriesErrorCopyWithImpl<StoreCategoriesError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreCategoriesError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'StoreState.categoriesError(message: $message)';
}


}

/// @nodoc
abstract mixin class $StoreCategoriesErrorCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory $StoreCategoriesErrorCopyWith(StoreCategoriesError value, $Res Function(StoreCategoriesError) _then) = _$StoreCategoriesErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$StoreCategoriesErrorCopyWithImpl<$Res>
    implements $StoreCategoriesErrorCopyWith<$Res> {
  _$StoreCategoriesErrorCopyWithImpl(this._self, this._then);

  final StoreCategoriesError _self;
  final $Res Function(StoreCategoriesError) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(StoreCategoriesError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class StoreSectionProductsLoading implements StoreState {
  const StoreSectionProductsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreSectionProductsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'StoreState.sectionProductsLoading()';
}


}




/// @nodoc


class StoreSectionProductsSuccess implements StoreState {
  const StoreSectionProductsSuccess(final  List<ProductListItem> products): _products = products;
  

 final  List<ProductListItem> _products;
 List<ProductListItem> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}


/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreSectionProductsSuccessCopyWith<StoreSectionProductsSuccess> get copyWith => _$StoreSectionProductsSuccessCopyWithImpl<StoreSectionProductsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreSectionProductsSuccess&&const DeepCollectionEquality().equals(other._products, _products));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_products));

@override
String toString() {
  return 'StoreState.sectionProductsSuccess(products: $products)';
}


}

/// @nodoc
abstract mixin class $StoreSectionProductsSuccessCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory $StoreSectionProductsSuccessCopyWith(StoreSectionProductsSuccess value, $Res Function(StoreSectionProductsSuccess) _then) = _$StoreSectionProductsSuccessCopyWithImpl;
@useResult
$Res call({
 List<ProductListItem> products
});




}
/// @nodoc
class _$StoreSectionProductsSuccessCopyWithImpl<$Res>
    implements $StoreSectionProductsSuccessCopyWith<$Res> {
  _$StoreSectionProductsSuccessCopyWithImpl(this._self, this._then);

  final StoreSectionProductsSuccess _self;
  final $Res Function(StoreSectionProductsSuccess) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? products = null,}) {
  return _then(StoreSectionProductsSuccess(
null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<ProductListItem>,
  ));
}


}

/// @nodoc


class StoreSectionProductsError implements StoreState {
  const StoreSectionProductsError({required this.message});
  

 final  String message;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreSectionProductsErrorCopyWith<StoreSectionProductsError> get copyWith => _$StoreSectionProductsErrorCopyWithImpl<StoreSectionProductsError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreSectionProductsError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'StoreState.sectionProductsError(message: $message)';
}


}

/// @nodoc
abstract mixin class $StoreSectionProductsErrorCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory $StoreSectionProductsErrorCopyWith(StoreSectionProductsError value, $Res Function(StoreSectionProductsError) _then) = _$StoreSectionProductsErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$StoreSectionProductsErrorCopyWithImpl<$Res>
    implements $StoreSectionProductsErrorCopyWith<$Res> {
  _$StoreSectionProductsErrorCopyWithImpl(this._self, this._then);

  final StoreSectionProductsError _self;
  final $Res Function(StoreSectionProductsError) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(StoreSectionProductsError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class StorePlatformCategoriesLoading implements StoreState {
  const StorePlatformCategoriesLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StorePlatformCategoriesLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'StoreState.platformCategoriesLoading()';
}


}




/// @nodoc


class StorePlatformCategoriesSuccess implements StoreState {
  const StorePlatformCategoriesSuccess(final  List<CategoryModel> categories): _categories = categories;
  

 final  List<CategoryModel> _categories;
 List<CategoryModel> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StorePlatformCategoriesSuccessCopyWith<StorePlatformCategoriesSuccess> get copyWith => _$StorePlatformCategoriesSuccessCopyWithImpl<StorePlatformCategoriesSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StorePlatformCategoriesSuccess&&const DeepCollectionEquality().equals(other._categories, _categories));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_categories));

@override
String toString() {
  return 'StoreState.platformCategoriesSuccess(categories: $categories)';
}


}

/// @nodoc
abstract mixin class $StorePlatformCategoriesSuccessCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory $StorePlatformCategoriesSuccessCopyWith(StorePlatformCategoriesSuccess value, $Res Function(StorePlatformCategoriesSuccess) _then) = _$StorePlatformCategoriesSuccessCopyWithImpl;
@useResult
$Res call({
 List<CategoryModel> categories
});




}
/// @nodoc
class _$StorePlatformCategoriesSuccessCopyWithImpl<$Res>
    implements $StorePlatformCategoriesSuccessCopyWith<$Res> {
  _$StorePlatformCategoriesSuccessCopyWithImpl(this._self, this._then);

  final StorePlatformCategoriesSuccess _self;
  final $Res Function(StorePlatformCategoriesSuccess) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? categories = null,}) {
  return _then(StorePlatformCategoriesSuccess(
null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<CategoryModel>,
  ));
}


}

/// @nodoc


class StorePlatformCategoriesError implements StoreState {
  const StorePlatformCategoriesError({required this.message});
  

 final  String message;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StorePlatformCategoriesErrorCopyWith<StorePlatformCategoriesError> get copyWith => _$StorePlatformCategoriesErrorCopyWithImpl<StorePlatformCategoriesError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StorePlatformCategoriesError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'StoreState.platformCategoriesError(message: $message)';
}


}

/// @nodoc
abstract mixin class $StorePlatformCategoriesErrorCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory $StorePlatformCategoriesErrorCopyWith(StorePlatformCategoriesError value, $Res Function(StorePlatformCategoriesError) _then) = _$StorePlatformCategoriesErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$StorePlatformCategoriesErrorCopyWithImpl<$Res>
    implements $StorePlatformCategoriesErrorCopyWith<$Res> {
  _$StorePlatformCategoriesErrorCopyWithImpl(this._self, this._then);

  final StorePlatformCategoriesError _self;
  final $Res Function(StorePlatformCategoriesError) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(StorePlatformCategoriesError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class StoreAddSectionLoading implements StoreState {
  const StoreAddSectionLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreAddSectionLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'StoreState.addSectionLoading()';
}


}




/// @nodoc


class StoreAddSectionSuccess implements StoreState {
  const StoreAddSectionSuccess();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreAddSectionSuccess);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'StoreState.addSectionSuccess()';
}


}




/// @nodoc


class StoreAddSectionError implements StoreState {
  const StoreAddSectionError({required this.message});
  

 final  String message;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreAddSectionErrorCopyWith<StoreAddSectionError> get copyWith => _$StoreAddSectionErrorCopyWithImpl<StoreAddSectionError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreAddSectionError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'StoreState.addSectionError(message: $message)';
}


}

/// @nodoc
abstract mixin class $StoreAddSectionErrorCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory $StoreAddSectionErrorCopyWith(StoreAddSectionError value, $Res Function(StoreAddSectionError) _then) = _$StoreAddSectionErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$StoreAddSectionErrorCopyWithImpl<$Res>
    implements $StoreAddSectionErrorCopyWith<$Res> {
  _$StoreAddSectionErrorCopyWithImpl(this._self, this._then);

  final StoreAddSectionError _self;
  final $Res Function(StoreAddSectionError) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(StoreAddSectionError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class StoreRemoveSectionLoading implements StoreState {
  const StoreRemoveSectionLoading();







@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreRemoveSectionLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'StoreState.removeSectionLoading()';
}


}




/// @nodoc


class StoreRemoveSectionSuccess implements StoreState {
  const StoreRemoveSectionSuccess(this.categoryId);


 final  String categoryId;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreRemoveSectionSuccessCopyWith<StoreRemoveSectionSuccess> get copyWith => _$StoreRemoveSectionSuccessCopyWithImpl<StoreRemoveSectionSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreRemoveSectionSuccess&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId));
}


@override
int get hashCode => Object.hash(runtimeType,categoryId);

@override
String toString() {
  return 'StoreState.removeSectionSuccess(categoryId: $categoryId)';
}


}

/// @nodoc
abstract mixin class $StoreRemoveSectionSuccessCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory $StoreRemoveSectionSuccessCopyWith(StoreRemoveSectionSuccess value, $Res Function(StoreRemoveSectionSuccess) _then) = _$StoreRemoveSectionSuccessCopyWithImpl;
@useResult
$Res call({
 String categoryId
});




}
/// @nodoc
class _$StoreRemoveSectionSuccessCopyWithImpl<$Res>
    implements $StoreRemoveSectionSuccessCopyWith<$Res> {
  _$StoreRemoveSectionSuccessCopyWithImpl(this._self, this._then);

  final StoreRemoveSectionSuccess _self;
  final $Res Function(StoreRemoveSectionSuccess) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? categoryId = null,}) {
  return _then(StoreRemoveSectionSuccess(
null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class StoreRemoveSectionError implements StoreState {
  const StoreRemoveSectionError({required this.message});


 final  String message;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreRemoveSectionErrorCopyWith<StoreRemoveSectionError> get copyWith => _$StoreRemoveSectionErrorCopyWithImpl<StoreRemoveSectionError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreRemoveSectionError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'StoreState.removeSectionError(message: $message)';
}


}

/// @nodoc
abstract mixin class $StoreRemoveSectionErrorCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory $StoreRemoveSectionErrorCopyWith(StoreRemoveSectionError value, $Res Function(StoreRemoveSectionError) _then) = _$StoreRemoveSectionErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$StoreRemoveSectionErrorCopyWithImpl<$Res>
    implements $StoreRemoveSectionErrorCopyWith<$Res> {
  _$StoreRemoveSectionErrorCopyWithImpl(this._self, this._then);

  final StoreRemoveSectionError _self;
  final $Res Function(StoreRemoveSectionError) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(StoreRemoveSectionError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class StoreUpdateLoading implements StoreState {
  const StoreUpdateLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreUpdateLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'StoreState.updateLoading()';
}


}




/// @nodoc


class StoreUpdateSuccess implements StoreState {
  const StoreUpdateSuccess();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreUpdateSuccess);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'StoreState.updateSuccess()';
}


}




/// @nodoc


class StoreUpdateError implements StoreState {
  const StoreUpdateError({required this.message, this.statusCode});
  

 final  String message;
 final  int? statusCode;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreUpdateErrorCopyWith<StoreUpdateError> get copyWith => _$StoreUpdateErrorCopyWithImpl<StoreUpdateError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreUpdateError&&(identical(other.message, message) || other.message == message)&&(identical(other.statusCode, statusCode) || other.statusCode == statusCode));
}


@override
int get hashCode => Object.hash(runtimeType,message,statusCode);

@override
String toString() {
  return 'StoreState.updateError(message: $message, statusCode: $statusCode)';
}


}

/// @nodoc
abstract mixin class $StoreUpdateErrorCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory $StoreUpdateErrorCopyWith(StoreUpdateError value, $Res Function(StoreUpdateError) _then) = _$StoreUpdateErrorCopyWithImpl;
@useResult
$Res call({
 String message, int? statusCode
});




}
/// @nodoc
class _$StoreUpdateErrorCopyWithImpl<$Res>
    implements $StoreUpdateErrorCopyWith<$Res> {
  _$StoreUpdateErrorCopyWithImpl(this._self, this._then);

  final StoreUpdateError _self;
  final $Res Function(StoreUpdateError) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,Object? statusCode = freezed,}) {
  return _then(StoreUpdateError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,statusCode: freezed == statusCode ? _self.statusCode : statusCode // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class StorePayoutLoading implements StoreState {
  const StorePayoutLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StorePayoutLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'StoreState.payoutLoading()';
}


}




/// @nodoc


class StorePayoutSuccess implements StoreState {
  const StorePayoutSuccess(this.details);
  

 final  BrandPayoutDetailsModel? details;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StorePayoutSuccessCopyWith<StorePayoutSuccess> get copyWith => _$StorePayoutSuccessCopyWithImpl<StorePayoutSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StorePayoutSuccess&&(identical(other.details, details) || other.details == details));
}


@override
int get hashCode => Object.hash(runtimeType,details);

@override
String toString() {
  return 'StoreState.payoutSuccess(details: $details)';
}


}

/// @nodoc
abstract mixin class $StorePayoutSuccessCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory $StorePayoutSuccessCopyWith(StorePayoutSuccess value, $Res Function(StorePayoutSuccess) _then) = _$StorePayoutSuccessCopyWithImpl;
@useResult
$Res call({
 BrandPayoutDetailsModel? details
});




}
/// @nodoc
class _$StorePayoutSuccessCopyWithImpl<$Res>
    implements $StorePayoutSuccessCopyWith<$Res> {
  _$StorePayoutSuccessCopyWithImpl(this._self, this._then);

  final StorePayoutSuccess _self;
  final $Res Function(StorePayoutSuccess) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? details = freezed,}) {
  return _then(StorePayoutSuccess(
freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as BrandPayoutDetailsModel?,
  ));
}


}

/// @nodoc


class StorePayoutError implements StoreState {
  const StorePayoutError({required this.message});
  

 final  String message;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StorePayoutErrorCopyWith<StorePayoutError> get copyWith => _$StorePayoutErrorCopyWithImpl<StorePayoutError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StorePayoutError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'StoreState.payoutError(message: $message)';
}


}

/// @nodoc
abstract mixin class $StorePayoutErrorCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory $StorePayoutErrorCopyWith(StorePayoutError value, $Res Function(StorePayoutError) _then) = _$StorePayoutErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$StorePayoutErrorCopyWithImpl<$Res>
    implements $StorePayoutErrorCopyWith<$Res> {
  _$StorePayoutErrorCopyWithImpl(this._self, this._then);

  final StorePayoutError _self;
  final $Res Function(StorePayoutError) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(StorePayoutError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class StorePayoutSaveLoading implements StoreState {
  const StorePayoutSaveLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StorePayoutSaveLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'StoreState.payoutSaveLoading()';
}


}




/// @nodoc


class StorePayoutSaveSuccess implements StoreState {
  const StorePayoutSaveSuccess(this.details);
  

 final  BrandPayoutDetailsModel details;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StorePayoutSaveSuccessCopyWith<StorePayoutSaveSuccess> get copyWith => _$StorePayoutSaveSuccessCopyWithImpl<StorePayoutSaveSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StorePayoutSaveSuccess&&(identical(other.details, details) || other.details == details));
}


@override
int get hashCode => Object.hash(runtimeType,details);

@override
String toString() {
  return 'StoreState.payoutSaveSuccess(details: $details)';
}


}

/// @nodoc
abstract mixin class $StorePayoutSaveSuccessCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory $StorePayoutSaveSuccessCopyWith(StorePayoutSaveSuccess value, $Res Function(StorePayoutSaveSuccess) _then) = _$StorePayoutSaveSuccessCopyWithImpl;
@useResult
$Res call({
 BrandPayoutDetailsModel details
});




}
/// @nodoc
class _$StorePayoutSaveSuccessCopyWithImpl<$Res>
    implements $StorePayoutSaveSuccessCopyWith<$Res> {
  _$StorePayoutSaveSuccessCopyWithImpl(this._self, this._then);

  final StorePayoutSaveSuccess _self;
  final $Res Function(StorePayoutSaveSuccess) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? details = null,}) {
  return _then(StorePayoutSaveSuccess(
null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as BrandPayoutDetailsModel,
  ));
}


}

/// @nodoc


class StorePayoutSaveError implements StoreState {
  const StorePayoutSaveError({required this.message});
  

 final  String message;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StorePayoutSaveErrorCopyWith<StorePayoutSaveError> get copyWith => _$StorePayoutSaveErrorCopyWithImpl<StorePayoutSaveError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StorePayoutSaveError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'StoreState.payoutSaveError(message: $message)';
}


}

/// @nodoc
abstract mixin class $StorePayoutSaveErrorCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory $StorePayoutSaveErrorCopyWith(StorePayoutSaveError value, $Res Function(StorePayoutSaveError) _then) = _$StorePayoutSaveErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$StorePayoutSaveErrorCopyWithImpl<$Res>
    implements $StorePayoutSaveErrorCopyWith<$Res> {
  _$StorePayoutSaveErrorCopyWithImpl(this._self, this._then);

  final StorePayoutSaveError _self;
  final $Res Function(StorePayoutSaveError) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(StorePayoutSaveError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
