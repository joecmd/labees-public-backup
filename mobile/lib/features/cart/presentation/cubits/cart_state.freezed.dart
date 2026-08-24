// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cart_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CartState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CartState()';
}


}

/// @nodoc
class $CartStateCopyWith<$Res>  {
$CartStateCopyWith(CartState _, $Res Function(CartState) __);
}


/// Adds pattern-matching-related methods to [CartState].
extension CartStatePatterns on CartState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( CartLoading value)?  loading,TResult Function( CartLoaded value)?  loaded,TResult Function( CartError value)?  error,TResult Function( CartItemAdding value)?  itemAdding,TResult Function( CartItemAddSuccess value)?  itemAddSuccess,TResult Function( CartItemAddError value)?  itemAddError,TResult Function( CartItemUpdating value)?  itemUpdating,TResult Function( CartItemUpdateSuccess value)?  itemUpdateSuccess,TResult Function( CartItemUpdateError value)?  itemUpdateError,TResult Function( CartItemRemoving value)?  itemRemoving,TResult Function( CartItemRemoveSuccess value)?  itemRemoveSuccess,TResult Function( CartItemRemoveError value)?  itemRemoveError,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case CartLoading() when loading != null:
return loading(_that);case CartLoaded() when loaded != null:
return loaded(_that);case CartError() when error != null:
return error(_that);case CartItemAdding() when itemAdding != null:
return itemAdding(_that);case CartItemAddSuccess() when itemAddSuccess != null:
return itemAddSuccess(_that);case CartItemAddError() when itemAddError != null:
return itemAddError(_that);case CartItemUpdating() when itemUpdating != null:
return itemUpdating(_that);case CartItemUpdateSuccess() when itemUpdateSuccess != null:
return itemUpdateSuccess(_that);case CartItemUpdateError() when itemUpdateError != null:
return itemUpdateError(_that);case CartItemRemoving() when itemRemoving != null:
return itemRemoving(_that);case CartItemRemoveSuccess() when itemRemoveSuccess != null:
return itemRemoveSuccess(_that);case CartItemRemoveError() when itemRemoveError != null:
return itemRemoveError(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( CartLoading value)  loading,required TResult Function( CartLoaded value)  loaded,required TResult Function( CartError value)  error,required TResult Function( CartItemAdding value)  itemAdding,required TResult Function( CartItemAddSuccess value)  itemAddSuccess,required TResult Function( CartItemAddError value)  itemAddError,required TResult Function( CartItemUpdating value)  itemUpdating,required TResult Function( CartItemUpdateSuccess value)  itemUpdateSuccess,required TResult Function( CartItemUpdateError value)  itemUpdateError,required TResult Function( CartItemRemoving value)  itemRemoving,required TResult Function( CartItemRemoveSuccess value)  itemRemoveSuccess,required TResult Function( CartItemRemoveError value)  itemRemoveError,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case CartLoading():
return loading(_that);case CartLoaded():
return loaded(_that);case CartError():
return error(_that);case CartItemAdding():
return itemAdding(_that);case CartItemAddSuccess():
return itemAddSuccess(_that);case CartItemAddError():
return itemAddError(_that);case CartItemUpdating():
return itemUpdating(_that);case CartItemUpdateSuccess():
return itemUpdateSuccess(_that);case CartItemUpdateError():
return itemUpdateError(_that);case CartItemRemoving():
return itemRemoving(_that);case CartItemRemoveSuccess():
return itemRemoveSuccess(_that);case CartItemRemoveError():
return itemRemoveError(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( CartLoading value)?  loading,TResult? Function( CartLoaded value)?  loaded,TResult? Function( CartError value)?  error,TResult? Function( CartItemAdding value)?  itemAdding,TResult? Function( CartItemAddSuccess value)?  itemAddSuccess,TResult? Function( CartItemAddError value)?  itemAddError,TResult? Function( CartItemUpdating value)?  itemUpdating,TResult? Function( CartItemUpdateSuccess value)?  itemUpdateSuccess,TResult? Function( CartItemUpdateError value)?  itemUpdateError,TResult? Function( CartItemRemoving value)?  itemRemoving,TResult? Function( CartItemRemoveSuccess value)?  itemRemoveSuccess,TResult? Function( CartItemRemoveError value)?  itemRemoveError,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case CartLoading() when loading != null:
return loading(_that);case CartLoaded() when loaded != null:
return loaded(_that);case CartError() when error != null:
return error(_that);case CartItemAdding() when itemAdding != null:
return itemAdding(_that);case CartItemAddSuccess() when itemAddSuccess != null:
return itemAddSuccess(_that);case CartItemAddError() when itemAddError != null:
return itemAddError(_that);case CartItemUpdating() when itemUpdating != null:
return itemUpdating(_that);case CartItemUpdateSuccess() when itemUpdateSuccess != null:
return itemUpdateSuccess(_that);case CartItemUpdateError() when itemUpdateError != null:
return itemUpdateError(_that);case CartItemRemoving() when itemRemoving != null:
return itemRemoving(_that);case CartItemRemoveSuccess() when itemRemoveSuccess != null:
return itemRemoveSuccess(_that);case CartItemRemoveError() when itemRemoveError != null:
return itemRemoveError(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( GetCartResponseModel cart)?  loaded,TResult Function( String message)?  error,TResult Function()?  itemAdding,TResult Function()?  itemAddSuccess,TResult Function( String message)?  itemAddError,TResult Function( String itemId)?  itemUpdating,TResult Function( String itemId,  CartItemModel updatedItem)?  itemUpdateSuccess,TResult Function( String itemId,  String message)?  itemUpdateError,TResult Function( String itemId)?  itemRemoving,TResult Function( String itemId)?  itemRemoveSuccess,TResult Function( String itemId,  String message)?  itemRemoveError,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case CartLoading() when loading != null:
return loading();case CartLoaded() when loaded != null:
return loaded(_that.cart);case CartError() when error != null:
return error(_that.message);case CartItemAdding() when itemAdding != null:
return itemAdding();case CartItemAddSuccess() when itemAddSuccess != null:
return itemAddSuccess();case CartItemAddError() when itemAddError != null:
return itemAddError(_that.message);case CartItemUpdating() when itemUpdating != null:
return itemUpdating(_that.itemId);case CartItemUpdateSuccess() when itemUpdateSuccess != null:
return itemUpdateSuccess(_that.itemId,_that.updatedItem);case CartItemUpdateError() when itemUpdateError != null:
return itemUpdateError(_that.itemId,_that.message);case CartItemRemoving() when itemRemoving != null:
return itemRemoving(_that.itemId);case CartItemRemoveSuccess() when itemRemoveSuccess != null:
return itemRemoveSuccess(_that.itemId);case CartItemRemoveError() when itemRemoveError != null:
return itemRemoveError(_that.itemId,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( GetCartResponseModel cart)  loaded,required TResult Function( String message)  error,required TResult Function()  itemAdding,required TResult Function()  itemAddSuccess,required TResult Function( String message)  itemAddError,required TResult Function( String itemId)  itemUpdating,required TResult Function( String itemId,  CartItemModel updatedItem)  itemUpdateSuccess,required TResult Function( String itemId,  String message)  itemUpdateError,required TResult Function( String itemId)  itemRemoving,required TResult Function( String itemId)  itemRemoveSuccess,required TResult Function( String itemId,  String message)  itemRemoveError,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case CartLoading():
return loading();case CartLoaded():
return loaded(_that.cart);case CartError():
return error(_that.message);case CartItemAdding():
return itemAdding();case CartItemAddSuccess():
return itemAddSuccess();case CartItemAddError():
return itemAddError(_that.message);case CartItemUpdating():
return itemUpdating(_that.itemId);case CartItemUpdateSuccess():
return itemUpdateSuccess(_that.itemId,_that.updatedItem);case CartItemUpdateError():
return itemUpdateError(_that.itemId,_that.message);case CartItemRemoving():
return itemRemoving(_that.itemId);case CartItemRemoveSuccess():
return itemRemoveSuccess(_that.itemId);case CartItemRemoveError():
return itemRemoveError(_that.itemId,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( GetCartResponseModel cart)?  loaded,TResult? Function( String message)?  error,TResult? Function()?  itemAdding,TResult? Function()?  itemAddSuccess,TResult? Function( String message)?  itemAddError,TResult? Function( String itemId)?  itemUpdating,TResult? Function( String itemId,  CartItemModel updatedItem)?  itemUpdateSuccess,TResult? Function( String itemId,  String message)?  itemUpdateError,TResult? Function( String itemId)?  itemRemoving,TResult? Function( String itemId)?  itemRemoveSuccess,TResult? Function( String itemId,  String message)?  itemRemoveError,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case CartLoading() when loading != null:
return loading();case CartLoaded() when loaded != null:
return loaded(_that.cart);case CartError() when error != null:
return error(_that.message);case CartItemAdding() when itemAdding != null:
return itemAdding();case CartItemAddSuccess() when itemAddSuccess != null:
return itemAddSuccess();case CartItemAddError() when itemAddError != null:
return itemAddError(_that.message);case CartItemUpdating() when itemUpdating != null:
return itemUpdating(_that.itemId);case CartItemUpdateSuccess() when itemUpdateSuccess != null:
return itemUpdateSuccess(_that.itemId,_that.updatedItem);case CartItemUpdateError() when itemUpdateError != null:
return itemUpdateError(_that.itemId,_that.message);case CartItemRemoving() when itemRemoving != null:
return itemRemoving(_that.itemId);case CartItemRemoveSuccess() when itemRemoveSuccess != null:
return itemRemoveSuccess(_that.itemId);case CartItemRemoveError() when itemRemoveError != null:
return itemRemoveError(_that.itemId,_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements CartState {
  const _Initial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CartState.initial()';
}


}




/// @nodoc


class CartLoading implements CartState {
  const CartLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CartState.loading()';
}


}




/// @nodoc


class CartLoaded implements CartState {
  const CartLoaded(this.cart);
  

 final  GetCartResponseModel cart;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartLoadedCopyWith<CartLoaded> get copyWith => _$CartLoadedCopyWithImpl<CartLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartLoaded&&(identical(other.cart, cart) || other.cart == cart));
}


@override
int get hashCode => Object.hash(runtimeType,cart);

@override
String toString() {
  return 'CartState.loaded(cart: $cart)';
}


}

/// @nodoc
abstract mixin class $CartLoadedCopyWith<$Res> implements $CartStateCopyWith<$Res> {
  factory $CartLoadedCopyWith(CartLoaded value, $Res Function(CartLoaded) _then) = _$CartLoadedCopyWithImpl;
@useResult
$Res call({
 GetCartResponseModel cart
});




}
/// @nodoc
class _$CartLoadedCopyWithImpl<$Res>
    implements $CartLoadedCopyWith<$Res> {
  _$CartLoadedCopyWithImpl(this._self, this._then);

  final CartLoaded _self;
  final $Res Function(CartLoaded) _then;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? cart = null,}) {
  return _then(CartLoaded(
null == cart ? _self.cart : cart // ignore: cast_nullable_to_non_nullable
as GetCartResponseModel,
  ));
}


}

/// @nodoc


class CartError implements CartState {
  const CartError(this.message);
  

 final  String message;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartErrorCopyWith<CartError> get copyWith => _$CartErrorCopyWithImpl<CartError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'CartState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $CartErrorCopyWith<$Res> implements $CartStateCopyWith<$Res> {
  factory $CartErrorCopyWith(CartError value, $Res Function(CartError) _then) = _$CartErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$CartErrorCopyWithImpl<$Res>
    implements $CartErrorCopyWith<$Res> {
  _$CartErrorCopyWithImpl(this._self, this._then);

  final CartError _self;
  final $Res Function(CartError) _then;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(CartError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CartItemAdding implements CartState {
  const CartItemAdding();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItemAdding);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CartState.itemAdding()';
}


}




/// @nodoc


class CartItemAddSuccess implements CartState {
  const CartItemAddSuccess();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItemAddSuccess);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CartState.itemAddSuccess()';
}


}




/// @nodoc


class CartItemAddError implements CartState {
  const CartItemAddError(this.message);
  

 final  String message;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartItemAddErrorCopyWith<CartItemAddError> get copyWith => _$CartItemAddErrorCopyWithImpl<CartItemAddError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItemAddError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'CartState.itemAddError(message: $message)';
}


}

/// @nodoc
abstract mixin class $CartItemAddErrorCopyWith<$Res> implements $CartStateCopyWith<$Res> {
  factory $CartItemAddErrorCopyWith(CartItemAddError value, $Res Function(CartItemAddError) _then) = _$CartItemAddErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$CartItemAddErrorCopyWithImpl<$Res>
    implements $CartItemAddErrorCopyWith<$Res> {
  _$CartItemAddErrorCopyWithImpl(this._self, this._then);

  final CartItemAddError _self;
  final $Res Function(CartItemAddError) _then;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(CartItemAddError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CartItemUpdating implements CartState {
  const CartItemUpdating(this.itemId);
  

 final  String itemId;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartItemUpdatingCopyWith<CartItemUpdating> get copyWith => _$CartItemUpdatingCopyWithImpl<CartItemUpdating>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItemUpdating&&(identical(other.itemId, itemId) || other.itemId == itemId));
}


@override
int get hashCode => Object.hash(runtimeType,itemId);

@override
String toString() {
  return 'CartState.itemUpdating(itemId: $itemId)';
}


}

/// @nodoc
abstract mixin class $CartItemUpdatingCopyWith<$Res> implements $CartStateCopyWith<$Res> {
  factory $CartItemUpdatingCopyWith(CartItemUpdating value, $Res Function(CartItemUpdating) _then) = _$CartItemUpdatingCopyWithImpl;
@useResult
$Res call({
 String itemId
});




}
/// @nodoc
class _$CartItemUpdatingCopyWithImpl<$Res>
    implements $CartItemUpdatingCopyWith<$Res> {
  _$CartItemUpdatingCopyWithImpl(this._self, this._then);

  final CartItemUpdating _self;
  final $Res Function(CartItemUpdating) _then;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? itemId = null,}) {
  return _then(CartItemUpdating(
null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CartItemUpdateSuccess implements CartState {
  const CartItemUpdateSuccess({required this.itemId, required this.updatedItem});
  

 final  String itemId;
 final  CartItemModel updatedItem;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartItemUpdateSuccessCopyWith<CartItemUpdateSuccess> get copyWith => _$CartItemUpdateSuccessCopyWithImpl<CartItemUpdateSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItemUpdateSuccess&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.updatedItem, updatedItem) || other.updatedItem == updatedItem));
}


@override
int get hashCode => Object.hash(runtimeType,itemId,updatedItem);

@override
String toString() {
  return 'CartState.itemUpdateSuccess(itemId: $itemId, updatedItem: $updatedItem)';
}


}

/// @nodoc
abstract mixin class $CartItemUpdateSuccessCopyWith<$Res> implements $CartStateCopyWith<$Res> {
  factory $CartItemUpdateSuccessCopyWith(CartItemUpdateSuccess value, $Res Function(CartItemUpdateSuccess) _then) = _$CartItemUpdateSuccessCopyWithImpl;
@useResult
$Res call({
 String itemId, CartItemModel updatedItem
});




}
/// @nodoc
class _$CartItemUpdateSuccessCopyWithImpl<$Res>
    implements $CartItemUpdateSuccessCopyWith<$Res> {
  _$CartItemUpdateSuccessCopyWithImpl(this._self, this._then);

  final CartItemUpdateSuccess _self;
  final $Res Function(CartItemUpdateSuccess) _then;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? itemId = null,Object? updatedItem = null,}) {
  return _then(CartItemUpdateSuccess(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,updatedItem: null == updatedItem ? _self.updatedItem : updatedItem // ignore: cast_nullable_to_non_nullable
as CartItemModel,
  ));
}


}

/// @nodoc


class CartItemUpdateError implements CartState {
  const CartItemUpdateError({required this.itemId, required this.message});
  

 final  String itemId;
 final  String message;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartItemUpdateErrorCopyWith<CartItemUpdateError> get copyWith => _$CartItemUpdateErrorCopyWithImpl<CartItemUpdateError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItemUpdateError&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,itemId,message);

@override
String toString() {
  return 'CartState.itemUpdateError(itemId: $itemId, message: $message)';
}


}

/// @nodoc
abstract mixin class $CartItemUpdateErrorCopyWith<$Res> implements $CartStateCopyWith<$Res> {
  factory $CartItemUpdateErrorCopyWith(CartItemUpdateError value, $Res Function(CartItemUpdateError) _then) = _$CartItemUpdateErrorCopyWithImpl;
@useResult
$Res call({
 String itemId, String message
});




}
/// @nodoc
class _$CartItemUpdateErrorCopyWithImpl<$Res>
    implements $CartItemUpdateErrorCopyWith<$Res> {
  _$CartItemUpdateErrorCopyWithImpl(this._self, this._then);

  final CartItemUpdateError _self;
  final $Res Function(CartItemUpdateError) _then;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? itemId = null,Object? message = null,}) {
  return _then(CartItemUpdateError(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CartItemRemoving implements CartState {
  const CartItemRemoving(this.itemId);
  

 final  String itemId;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartItemRemovingCopyWith<CartItemRemoving> get copyWith => _$CartItemRemovingCopyWithImpl<CartItemRemoving>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItemRemoving&&(identical(other.itemId, itemId) || other.itemId == itemId));
}


@override
int get hashCode => Object.hash(runtimeType,itemId);

@override
String toString() {
  return 'CartState.itemRemoving(itemId: $itemId)';
}


}

/// @nodoc
abstract mixin class $CartItemRemovingCopyWith<$Res> implements $CartStateCopyWith<$Res> {
  factory $CartItemRemovingCopyWith(CartItemRemoving value, $Res Function(CartItemRemoving) _then) = _$CartItemRemovingCopyWithImpl;
@useResult
$Res call({
 String itemId
});




}
/// @nodoc
class _$CartItemRemovingCopyWithImpl<$Res>
    implements $CartItemRemovingCopyWith<$Res> {
  _$CartItemRemovingCopyWithImpl(this._self, this._then);

  final CartItemRemoving _self;
  final $Res Function(CartItemRemoving) _then;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? itemId = null,}) {
  return _then(CartItemRemoving(
null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CartItemRemoveSuccess implements CartState {
  const CartItemRemoveSuccess({required this.itemId});
  

 final  String itemId;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartItemRemoveSuccessCopyWith<CartItemRemoveSuccess> get copyWith => _$CartItemRemoveSuccessCopyWithImpl<CartItemRemoveSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItemRemoveSuccess&&(identical(other.itemId, itemId) || other.itemId == itemId));
}


@override
int get hashCode => Object.hash(runtimeType,itemId);

@override
String toString() {
  return 'CartState.itemRemoveSuccess(itemId: $itemId)';
}


}

/// @nodoc
abstract mixin class $CartItemRemoveSuccessCopyWith<$Res> implements $CartStateCopyWith<$Res> {
  factory $CartItemRemoveSuccessCopyWith(CartItemRemoveSuccess value, $Res Function(CartItemRemoveSuccess) _then) = _$CartItemRemoveSuccessCopyWithImpl;
@useResult
$Res call({
 String itemId
});




}
/// @nodoc
class _$CartItemRemoveSuccessCopyWithImpl<$Res>
    implements $CartItemRemoveSuccessCopyWith<$Res> {
  _$CartItemRemoveSuccessCopyWithImpl(this._self, this._then);

  final CartItemRemoveSuccess _self;
  final $Res Function(CartItemRemoveSuccess) _then;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? itemId = null,}) {
  return _then(CartItemRemoveSuccess(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CartItemRemoveError implements CartState {
  const CartItemRemoveError({required this.itemId, required this.message});
  

 final  String itemId;
 final  String message;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartItemRemoveErrorCopyWith<CartItemRemoveError> get copyWith => _$CartItemRemoveErrorCopyWithImpl<CartItemRemoveError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItemRemoveError&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,itemId,message);

@override
String toString() {
  return 'CartState.itemRemoveError(itemId: $itemId, message: $message)';
}


}

/// @nodoc
abstract mixin class $CartItemRemoveErrorCopyWith<$Res> implements $CartStateCopyWith<$Res> {
  factory $CartItemRemoveErrorCopyWith(CartItemRemoveError value, $Res Function(CartItemRemoveError) _then) = _$CartItemRemoveErrorCopyWithImpl;
@useResult
$Res call({
 String itemId, String message
});




}
/// @nodoc
class _$CartItemRemoveErrorCopyWithImpl<$Res>
    implements $CartItemRemoveErrorCopyWith<$Res> {
  _$CartItemRemoveErrorCopyWithImpl(this._self, this._then);

  final CartItemRemoveError _self;
  final $Res Function(CartItemRemoveError) _then;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? itemId = null,Object? message = null,}) {
  return _then(CartItemRemoveError(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
