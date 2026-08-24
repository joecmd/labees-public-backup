// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HomeState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HomeState()';
}


}

/// @nodoc
class $HomeStateCopyWith<$Res>  {
$HomeStateCopyWith(HomeState _, $Res Function(HomeState) __);
}


/// Adds pattern-matching-related methods to [HomeState].
extension HomeStatePatterns on HomeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( HomeBannersLoading value)?  bannersLoading,TResult Function( HomeBannersLoaded value)?  bannersLoaded,TResult Function( HomeBannersError value)?  bannersError,TResult Function( HomeSearchLoading value)?  searchLoading,TResult Function( HomeSearchLoaded value)?  searchLoaded,TResult Function( HomeSearchError value)?  searchError,TResult Function( HomeCategoriesLoading value)?  categoriesLoading,TResult Function( HomeCategoriesLoaded value)?  categoriesLoaded,TResult Function( HomeCategoriesError value)?  categoriesError,TResult Function( HomeExploreProductsLoading value)?  exploreProductsLoading,TResult Function( HomeExploreProductsLoaded value)?  exploreProductsLoaded,TResult Function( HomeExploreProductsError value)?  exploreProductsError,TResult Function( HomeExploreBrandsLoading value)?  exploreBrandsLoading,TResult Function( HomeExploreBrandsLoaded value)?  exploreBrandsLoaded,TResult Function( HomeExploreBrandsError value)?  exploreBrandsError,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case HomeBannersLoading() when bannersLoading != null:
return bannersLoading(_that);case HomeBannersLoaded() when bannersLoaded != null:
return bannersLoaded(_that);case HomeBannersError() when bannersError != null:
return bannersError(_that);case HomeSearchLoading() when searchLoading != null:
return searchLoading(_that);case HomeSearchLoaded() when searchLoaded != null:
return searchLoaded(_that);case HomeSearchError() when searchError != null:
return searchError(_that);case HomeCategoriesLoading() when categoriesLoading != null:
return categoriesLoading(_that);case HomeCategoriesLoaded() when categoriesLoaded != null:
return categoriesLoaded(_that);case HomeCategoriesError() when categoriesError != null:
return categoriesError(_that);case HomeExploreProductsLoading() when exploreProductsLoading != null:
return exploreProductsLoading(_that);case HomeExploreProductsLoaded() when exploreProductsLoaded != null:
return exploreProductsLoaded(_that);case HomeExploreProductsError() when exploreProductsError != null:
return exploreProductsError(_that);case HomeExploreBrandsLoading() when exploreBrandsLoading != null:
return exploreBrandsLoading(_that);case HomeExploreBrandsLoaded() when exploreBrandsLoaded != null:
return exploreBrandsLoaded(_that);case HomeExploreBrandsError() when exploreBrandsError != null:
return exploreBrandsError(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( HomeBannersLoading value)  bannersLoading,required TResult Function( HomeBannersLoaded value)  bannersLoaded,required TResult Function( HomeBannersError value)  bannersError,required TResult Function( HomeSearchLoading value)  searchLoading,required TResult Function( HomeSearchLoaded value)  searchLoaded,required TResult Function( HomeSearchError value)  searchError,required TResult Function( HomeCategoriesLoading value)  categoriesLoading,required TResult Function( HomeCategoriesLoaded value)  categoriesLoaded,required TResult Function( HomeCategoriesError value)  categoriesError,required TResult Function( HomeExploreProductsLoading value)  exploreProductsLoading,required TResult Function( HomeExploreProductsLoaded value)  exploreProductsLoaded,required TResult Function( HomeExploreProductsError value)  exploreProductsError,required TResult Function( HomeExploreBrandsLoading value)  exploreBrandsLoading,required TResult Function( HomeExploreBrandsLoaded value)  exploreBrandsLoaded,required TResult Function( HomeExploreBrandsError value)  exploreBrandsError,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case HomeBannersLoading():
return bannersLoading(_that);case HomeBannersLoaded():
return bannersLoaded(_that);case HomeBannersError():
return bannersError(_that);case HomeSearchLoading():
return searchLoading(_that);case HomeSearchLoaded():
return searchLoaded(_that);case HomeSearchError():
return searchError(_that);case HomeCategoriesLoading():
return categoriesLoading(_that);case HomeCategoriesLoaded():
return categoriesLoaded(_that);case HomeCategoriesError():
return categoriesError(_that);case HomeExploreProductsLoading():
return exploreProductsLoading(_that);case HomeExploreProductsLoaded():
return exploreProductsLoaded(_that);case HomeExploreProductsError():
return exploreProductsError(_that);case HomeExploreBrandsLoading():
return exploreBrandsLoading(_that);case HomeExploreBrandsLoaded():
return exploreBrandsLoaded(_that);case HomeExploreBrandsError():
return exploreBrandsError(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( HomeBannersLoading value)?  bannersLoading,TResult? Function( HomeBannersLoaded value)?  bannersLoaded,TResult? Function( HomeBannersError value)?  bannersError,TResult? Function( HomeSearchLoading value)?  searchLoading,TResult? Function( HomeSearchLoaded value)?  searchLoaded,TResult? Function( HomeSearchError value)?  searchError,TResult? Function( HomeCategoriesLoading value)?  categoriesLoading,TResult? Function( HomeCategoriesLoaded value)?  categoriesLoaded,TResult? Function( HomeCategoriesError value)?  categoriesError,TResult? Function( HomeExploreProductsLoading value)?  exploreProductsLoading,TResult? Function( HomeExploreProductsLoaded value)?  exploreProductsLoaded,TResult? Function( HomeExploreProductsError value)?  exploreProductsError,TResult? Function( HomeExploreBrandsLoading value)?  exploreBrandsLoading,TResult? Function( HomeExploreBrandsLoaded value)?  exploreBrandsLoaded,TResult? Function( HomeExploreBrandsError value)?  exploreBrandsError,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case HomeBannersLoading() when bannersLoading != null:
return bannersLoading(_that);case HomeBannersLoaded() when bannersLoaded != null:
return bannersLoaded(_that);case HomeBannersError() when bannersError != null:
return bannersError(_that);case HomeSearchLoading() when searchLoading != null:
return searchLoading(_that);case HomeSearchLoaded() when searchLoaded != null:
return searchLoaded(_that);case HomeSearchError() when searchError != null:
return searchError(_that);case HomeCategoriesLoading() when categoriesLoading != null:
return categoriesLoading(_that);case HomeCategoriesLoaded() when categoriesLoaded != null:
return categoriesLoaded(_that);case HomeCategoriesError() when categoriesError != null:
return categoriesError(_that);case HomeExploreProductsLoading() when exploreProductsLoading != null:
return exploreProductsLoading(_that);case HomeExploreProductsLoaded() when exploreProductsLoaded != null:
return exploreProductsLoaded(_that);case HomeExploreProductsError() when exploreProductsError != null:
return exploreProductsError(_that);case HomeExploreBrandsLoading() when exploreBrandsLoading != null:
return exploreBrandsLoading(_that);case HomeExploreBrandsLoaded() when exploreBrandsLoaded != null:
return exploreBrandsLoaded(_that);case HomeExploreBrandsError() when exploreBrandsError != null:
return exploreBrandsError(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  bannersLoading,TResult Function( List<BannerModel> banners)?  bannersLoaded,TResult Function( String message)?  bannersError,TResult Function()?  searchLoading,TResult Function( SearchDataModel searchData)?  searchLoaded,TResult Function( String message)?  searchError,TResult Function()?  categoriesLoading,TResult Function( AllCategoriesDataModel categoriesData)?  categoriesLoaded,TResult Function( String message)?  categoriesError,TResult Function()?  exploreProductsLoading,TResult Function( AllProductsDataModel productsData)?  exploreProductsLoaded,TResult Function( String message)?  exploreProductsError,TResult Function()?  exploreBrandsLoading,TResult Function( AllBrandsDataModel brandsData)?  exploreBrandsLoaded,TResult Function( String message)?  exploreBrandsError,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case HomeBannersLoading() when bannersLoading != null:
return bannersLoading();case HomeBannersLoaded() when bannersLoaded != null:
return bannersLoaded(_that.banners);case HomeBannersError() when bannersError != null:
return bannersError(_that.message);case HomeSearchLoading() when searchLoading != null:
return searchLoading();case HomeSearchLoaded() when searchLoaded != null:
return searchLoaded(_that.searchData);case HomeSearchError() when searchError != null:
return searchError(_that.message);case HomeCategoriesLoading() when categoriesLoading != null:
return categoriesLoading();case HomeCategoriesLoaded() when categoriesLoaded != null:
return categoriesLoaded(_that.categoriesData);case HomeCategoriesError() when categoriesError != null:
return categoriesError(_that.message);case HomeExploreProductsLoading() when exploreProductsLoading != null:
return exploreProductsLoading();case HomeExploreProductsLoaded() when exploreProductsLoaded != null:
return exploreProductsLoaded(_that.productsData);case HomeExploreProductsError() when exploreProductsError != null:
return exploreProductsError(_that.message);case HomeExploreBrandsLoading() when exploreBrandsLoading != null:
return exploreBrandsLoading();case HomeExploreBrandsLoaded() when exploreBrandsLoaded != null:
return exploreBrandsLoaded(_that.brandsData);case HomeExploreBrandsError() when exploreBrandsError != null:
return exploreBrandsError(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  bannersLoading,required TResult Function( List<BannerModel> banners)  bannersLoaded,required TResult Function( String message)  bannersError,required TResult Function()  searchLoading,required TResult Function( SearchDataModel searchData)  searchLoaded,required TResult Function( String message)  searchError,required TResult Function()  categoriesLoading,required TResult Function( AllCategoriesDataModel categoriesData)  categoriesLoaded,required TResult Function( String message)  categoriesError,required TResult Function()  exploreProductsLoading,required TResult Function( AllProductsDataModel productsData)  exploreProductsLoaded,required TResult Function( String message)  exploreProductsError,required TResult Function()  exploreBrandsLoading,required TResult Function( AllBrandsDataModel brandsData)  exploreBrandsLoaded,required TResult Function( String message)  exploreBrandsError,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case HomeBannersLoading():
return bannersLoading();case HomeBannersLoaded():
return bannersLoaded(_that.banners);case HomeBannersError():
return bannersError(_that.message);case HomeSearchLoading():
return searchLoading();case HomeSearchLoaded():
return searchLoaded(_that.searchData);case HomeSearchError():
return searchError(_that.message);case HomeCategoriesLoading():
return categoriesLoading();case HomeCategoriesLoaded():
return categoriesLoaded(_that.categoriesData);case HomeCategoriesError():
return categoriesError(_that.message);case HomeExploreProductsLoading():
return exploreProductsLoading();case HomeExploreProductsLoaded():
return exploreProductsLoaded(_that.productsData);case HomeExploreProductsError():
return exploreProductsError(_that.message);case HomeExploreBrandsLoading():
return exploreBrandsLoading();case HomeExploreBrandsLoaded():
return exploreBrandsLoaded(_that.brandsData);case HomeExploreBrandsError():
return exploreBrandsError(_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  bannersLoading,TResult? Function( List<BannerModel> banners)?  bannersLoaded,TResult? Function( String message)?  bannersError,TResult? Function()?  searchLoading,TResult? Function( SearchDataModel searchData)?  searchLoaded,TResult? Function( String message)?  searchError,TResult? Function()?  categoriesLoading,TResult? Function( AllCategoriesDataModel categoriesData)?  categoriesLoaded,TResult? Function( String message)?  categoriesError,TResult? Function()?  exploreProductsLoading,TResult? Function( AllProductsDataModel productsData)?  exploreProductsLoaded,TResult? Function( String message)?  exploreProductsError,TResult? Function()?  exploreBrandsLoading,TResult? Function( AllBrandsDataModel brandsData)?  exploreBrandsLoaded,TResult? Function( String message)?  exploreBrandsError,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case HomeBannersLoading() when bannersLoading != null:
return bannersLoading();case HomeBannersLoaded() when bannersLoaded != null:
return bannersLoaded(_that.banners);case HomeBannersError() when bannersError != null:
return bannersError(_that.message);case HomeSearchLoading() when searchLoading != null:
return searchLoading();case HomeSearchLoaded() when searchLoaded != null:
return searchLoaded(_that.searchData);case HomeSearchError() when searchError != null:
return searchError(_that.message);case HomeCategoriesLoading() when categoriesLoading != null:
return categoriesLoading();case HomeCategoriesLoaded() when categoriesLoaded != null:
return categoriesLoaded(_that.categoriesData);case HomeCategoriesError() when categoriesError != null:
return categoriesError(_that.message);case HomeExploreProductsLoading() when exploreProductsLoading != null:
return exploreProductsLoading();case HomeExploreProductsLoaded() when exploreProductsLoaded != null:
return exploreProductsLoaded(_that.productsData);case HomeExploreProductsError() when exploreProductsError != null:
return exploreProductsError(_that.message);case HomeExploreBrandsLoading() when exploreBrandsLoading != null:
return exploreBrandsLoading();case HomeExploreBrandsLoaded() when exploreBrandsLoaded != null:
return exploreBrandsLoaded(_that.brandsData);case HomeExploreBrandsError() when exploreBrandsError != null:
return exploreBrandsError(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements HomeState {
  const _Initial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HomeState.initial()';
}


}




/// @nodoc


class HomeBannersLoading implements HomeState {
  const HomeBannersLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeBannersLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HomeState.bannersLoading()';
}


}




/// @nodoc


class HomeBannersLoaded implements HomeState {
  const HomeBannersLoaded(final  List<BannerModel> banners): _banners = banners;
  

 final  List<BannerModel> _banners;
 List<BannerModel> get banners {
  if (_banners is EqualUnmodifiableListView) return _banners;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_banners);
}


/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeBannersLoadedCopyWith<HomeBannersLoaded> get copyWith => _$HomeBannersLoadedCopyWithImpl<HomeBannersLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeBannersLoaded&&const DeepCollectionEquality().equals(other._banners, _banners));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_banners));

@override
String toString() {
  return 'HomeState.bannersLoaded(banners: $banners)';
}


}

/// @nodoc
abstract mixin class $HomeBannersLoadedCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory $HomeBannersLoadedCopyWith(HomeBannersLoaded value, $Res Function(HomeBannersLoaded) _then) = _$HomeBannersLoadedCopyWithImpl;
@useResult
$Res call({
 List<BannerModel> banners
});




}
/// @nodoc
class _$HomeBannersLoadedCopyWithImpl<$Res>
    implements $HomeBannersLoadedCopyWith<$Res> {
  _$HomeBannersLoadedCopyWithImpl(this._self, this._then);

  final HomeBannersLoaded _self;
  final $Res Function(HomeBannersLoaded) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? banners = null,}) {
  return _then(HomeBannersLoaded(
null == banners ? _self._banners : banners // ignore: cast_nullable_to_non_nullable
as List<BannerModel>,
  ));
}


}

/// @nodoc


class HomeBannersError implements HomeState {
  const HomeBannersError(this.message);
  

 final  String message;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeBannersErrorCopyWith<HomeBannersError> get copyWith => _$HomeBannersErrorCopyWithImpl<HomeBannersError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeBannersError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'HomeState.bannersError(message: $message)';
}


}

/// @nodoc
abstract mixin class $HomeBannersErrorCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory $HomeBannersErrorCopyWith(HomeBannersError value, $Res Function(HomeBannersError) _then) = _$HomeBannersErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$HomeBannersErrorCopyWithImpl<$Res>
    implements $HomeBannersErrorCopyWith<$Res> {
  _$HomeBannersErrorCopyWithImpl(this._self, this._then);

  final HomeBannersError _self;
  final $Res Function(HomeBannersError) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(HomeBannersError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class HomeSearchLoading implements HomeState {
  const HomeSearchLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeSearchLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HomeState.searchLoading()';
}


}




/// @nodoc


class HomeSearchLoaded implements HomeState {
  const HomeSearchLoaded(this.searchData);
  

 final  SearchDataModel searchData;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeSearchLoadedCopyWith<HomeSearchLoaded> get copyWith => _$HomeSearchLoadedCopyWithImpl<HomeSearchLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeSearchLoaded&&(identical(other.searchData, searchData) || other.searchData == searchData));
}


@override
int get hashCode => Object.hash(runtimeType,searchData);

@override
String toString() {
  return 'HomeState.searchLoaded(searchData: $searchData)';
}


}

/// @nodoc
abstract mixin class $HomeSearchLoadedCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory $HomeSearchLoadedCopyWith(HomeSearchLoaded value, $Res Function(HomeSearchLoaded) _then) = _$HomeSearchLoadedCopyWithImpl;
@useResult
$Res call({
 SearchDataModel searchData
});




}
/// @nodoc
class _$HomeSearchLoadedCopyWithImpl<$Res>
    implements $HomeSearchLoadedCopyWith<$Res> {
  _$HomeSearchLoadedCopyWithImpl(this._self, this._then);

  final HomeSearchLoaded _self;
  final $Res Function(HomeSearchLoaded) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? searchData = null,}) {
  return _then(HomeSearchLoaded(
null == searchData ? _self.searchData : searchData // ignore: cast_nullable_to_non_nullable
as SearchDataModel,
  ));
}


}

/// @nodoc


class HomeSearchError implements HomeState {
  const HomeSearchError(this.message);
  

 final  String message;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeSearchErrorCopyWith<HomeSearchError> get copyWith => _$HomeSearchErrorCopyWithImpl<HomeSearchError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeSearchError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'HomeState.searchError(message: $message)';
}


}

/// @nodoc
abstract mixin class $HomeSearchErrorCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory $HomeSearchErrorCopyWith(HomeSearchError value, $Res Function(HomeSearchError) _then) = _$HomeSearchErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$HomeSearchErrorCopyWithImpl<$Res>
    implements $HomeSearchErrorCopyWith<$Res> {
  _$HomeSearchErrorCopyWithImpl(this._self, this._then);

  final HomeSearchError _self;
  final $Res Function(HomeSearchError) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(HomeSearchError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class HomeCategoriesLoading implements HomeState {
  const HomeCategoriesLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeCategoriesLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HomeState.categoriesLoading()';
}


}




/// @nodoc


class HomeCategoriesLoaded implements HomeState {
  const HomeCategoriesLoaded(this.categoriesData);
  

 final  AllCategoriesDataModel categoriesData;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeCategoriesLoadedCopyWith<HomeCategoriesLoaded> get copyWith => _$HomeCategoriesLoadedCopyWithImpl<HomeCategoriesLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeCategoriesLoaded&&(identical(other.categoriesData, categoriesData) || other.categoriesData == categoriesData));
}


@override
int get hashCode => Object.hash(runtimeType,categoriesData);

@override
String toString() {
  return 'HomeState.categoriesLoaded(categoriesData: $categoriesData)';
}


}

/// @nodoc
abstract mixin class $HomeCategoriesLoadedCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory $HomeCategoriesLoadedCopyWith(HomeCategoriesLoaded value, $Res Function(HomeCategoriesLoaded) _then) = _$HomeCategoriesLoadedCopyWithImpl;
@useResult
$Res call({
 AllCategoriesDataModel categoriesData
});




}
/// @nodoc
class _$HomeCategoriesLoadedCopyWithImpl<$Res>
    implements $HomeCategoriesLoadedCopyWith<$Res> {
  _$HomeCategoriesLoadedCopyWithImpl(this._self, this._then);

  final HomeCategoriesLoaded _self;
  final $Res Function(HomeCategoriesLoaded) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? categoriesData = null,}) {
  return _then(HomeCategoriesLoaded(
null == categoriesData ? _self.categoriesData : categoriesData // ignore: cast_nullable_to_non_nullable
as AllCategoriesDataModel,
  ));
}


}

/// @nodoc


class HomeCategoriesError implements HomeState {
  const HomeCategoriesError(this.message);
  

 final  String message;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeCategoriesErrorCopyWith<HomeCategoriesError> get copyWith => _$HomeCategoriesErrorCopyWithImpl<HomeCategoriesError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeCategoriesError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'HomeState.categoriesError(message: $message)';
}


}

/// @nodoc
abstract mixin class $HomeCategoriesErrorCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory $HomeCategoriesErrorCopyWith(HomeCategoriesError value, $Res Function(HomeCategoriesError) _then) = _$HomeCategoriesErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$HomeCategoriesErrorCopyWithImpl<$Res>
    implements $HomeCategoriesErrorCopyWith<$Res> {
  _$HomeCategoriesErrorCopyWithImpl(this._self, this._then);

  final HomeCategoriesError _self;
  final $Res Function(HomeCategoriesError) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(HomeCategoriesError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class HomeExploreProductsLoading implements HomeState {
  const HomeExploreProductsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeExploreProductsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HomeState.exploreProductsLoading()';
}


}




/// @nodoc


class HomeExploreProductsLoaded implements HomeState {
  const HomeExploreProductsLoaded(this.productsData);
  

 final  AllProductsDataModel productsData;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeExploreProductsLoadedCopyWith<HomeExploreProductsLoaded> get copyWith => _$HomeExploreProductsLoadedCopyWithImpl<HomeExploreProductsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeExploreProductsLoaded&&(identical(other.productsData, productsData) || other.productsData == productsData));
}


@override
int get hashCode => Object.hash(runtimeType,productsData);

@override
String toString() {
  return 'HomeState.exploreProductsLoaded(productsData: $productsData)';
}


}

/// @nodoc
abstract mixin class $HomeExploreProductsLoadedCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory $HomeExploreProductsLoadedCopyWith(HomeExploreProductsLoaded value, $Res Function(HomeExploreProductsLoaded) _then) = _$HomeExploreProductsLoadedCopyWithImpl;
@useResult
$Res call({
 AllProductsDataModel productsData
});




}
/// @nodoc
class _$HomeExploreProductsLoadedCopyWithImpl<$Res>
    implements $HomeExploreProductsLoadedCopyWith<$Res> {
  _$HomeExploreProductsLoadedCopyWithImpl(this._self, this._then);

  final HomeExploreProductsLoaded _self;
  final $Res Function(HomeExploreProductsLoaded) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? productsData = null,}) {
  return _then(HomeExploreProductsLoaded(
null == productsData ? _self.productsData : productsData // ignore: cast_nullable_to_non_nullable
as AllProductsDataModel,
  ));
}


}

/// @nodoc


class HomeExploreProductsError implements HomeState {
  const HomeExploreProductsError(this.message);
  

 final  String message;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeExploreProductsErrorCopyWith<HomeExploreProductsError> get copyWith => _$HomeExploreProductsErrorCopyWithImpl<HomeExploreProductsError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeExploreProductsError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'HomeState.exploreProductsError(message: $message)';
}


}

/// @nodoc
abstract mixin class $HomeExploreProductsErrorCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory $HomeExploreProductsErrorCopyWith(HomeExploreProductsError value, $Res Function(HomeExploreProductsError) _then) = _$HomeExploreProductsErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$HomeExploreProductsErrorCopyWithImpl<$Res>
    implements $HomeExploreProductsErrorCopyWith<$Res> {
  _$HomeExploreProductsErrorCopyWithImpl(this._self, this._then);

  final HomeExploreProductsError _self;
  final $Res Function(HomeExploreProductsError) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(HomeExploreProductsError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class HomeExploreBrandsLoading implements HomeState {
  const HomeExploreBrandsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeExploreBrandsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HomeState.exploreBrandsLoading()';
}


}




/// @nodoc


class HomeExploreBrandsLoaded implements HomeState {
  const HomeExploreBrandsLoaded(this.brandsData);
  

 final  AllBrandsDataModel brandsData;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeExploreBrandsLoadedCopyWith<HomeExploreBrandsLoaded> get copyWith => _$HomeExploreBrandsLoadedCopyWithImpl<HomeExploreBrandsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeExploreBrandsLoaded&&(identical(other.brandsData, brandsData) || other.brandsData == brandsData));
}


@override
int get hashCode => Object.hash(runtimeType,brandsData);

@override
String toString() {
  return 'HomeState.exploreBrandsLoaded(brandsData: $brandsData)';
}


}

/// @nodoc
abstract mixin class $HomeExploreBrandsLoadedCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory $HomeExploreBrandsLoadedCopyWith(HomeExploreBrandsLoaded value, $Res Function(HomeExploreBrandsLoaded) _then) = _$HomeExploreBrandsLoadedCopyWithImpl;
@useResult
$Res call({
 AllBrandsDataModel brandsData
});




}
/// @nodoc
class _$HomeExploreBrandsLoadedCopyWithImpl<$Res>
    implements $HomeExploreBrandsLoadedCopyWith<$Res> {
  _$HomeExploreBrandsLoadedCopyWithImpl(this._self, this._then);

  final HomeExploreBrandsLoaded _self;
  final $Res Function(HomeExploreBrandsLoaded) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? brandsData = null,}) {
  return _then(HomeExploreBrandsLoaded(
null == brandsData ? _self.brandsData : brandsData // ignore: cast_nullable_to_non_nullable
as AllBrandsDataModel,
  ));
}


}

/// @nodoc


class HomeExploreBrandsError implements HomeState {
  const HomeExploreBrandsError(this.message);
  

 final  String message;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeExploreBrandsErrorCopyWith<HomeExploreBrandsError> get copyWith => _$HomeExploreBrandsErrorCopyWithImpl<HomeExploreBrandsError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeExploreBrandsError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'HomeState.exploreBrandsError(message: $message)';
}


}

/// @nodoc
abstract mixin class $HomeExploreBrandsErrorCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory $HomeExploreBrandsErrorCopyWith(HomeExploreBrandsError value, $Res Function(HomeExploreBrandsError) _then) = _$HomeExploreBrandsErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$HomeExploreBrandsErrorCopyWithImpl<$Res>
    implements $HomeExploreBrandsErrorCopyWith<$Res> {
  _$HomeExploreBrandsErrorCopyWithImpl(this._self, this._then);

  final HomeExploreBrandsError _self;
  final $Res Function(HomeExploreBrandsError) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(HomeExploreBrandsError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
