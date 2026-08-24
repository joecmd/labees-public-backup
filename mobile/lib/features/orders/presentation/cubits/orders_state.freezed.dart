// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'orders_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OrdersState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrdersState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OrdersState()';
}


}

/// @nodoc
class $OrdersStateCopyWith<$Res>  {
$OrdersStateCopyWith(OrdersState _, $Res Function(OrdersState) __);
}


/// Adds pattern-matching-related methods to [OrdersState].
extension OrdersStatePatterns on OrdersState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( _OrdersLoading value)?  ordersLoading,TResult Function( _OrdersSuccess value)?  ordersSuccess,TResult Function( _OrdersError value)?  ordersError,TResult Function( _OrderDetailsLoading value)?  orderDetailsLoading,TResult Function( _OrderDetailsSuccess value)?  orderDetailsSuccess,TResult Function( _OrderDetailsError value)?  orderDetailsError,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _OrdersLoading() when ordersLoading != null:
return ordersLoading(_that);case _OrdersSuccess() when ordersSuccess != null:
return ordersSuccess(_that);case _OrdersError() when ordersError != null:
return ordersError(_that);case _OrderDetailsLoading() when orderDetailsLoading != null:
return orderDetailsLoading(_that);case _OrderDetailsSuccess() when orderDetailsSuccess != null:
return orderDetailsSuccess(_that);case _OrderDetailsError() when orderDetailsError != null:
return orderDetailsError(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( _OrdersLoading value)  ordersLoading,required TResult Function( _OrdersSuccess value)  ordersSuccess,required TResult Function( _OrdersError value)  ordersError,required TResult Function( _OrderDetailsLoading value)  orderDetailsLoading,required TResult Function( _OrderDetailsSuccess value)  orderDetailsSuccess,required TResult Function( _OrderDetailsError value)  orderDetailsError,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case _OrdersLoading():
return ordersLoading(_that);case _OrdersSuccess():
return ordersSuccess(_that);case _OrdersError():
return ordersError(_that);case _OrderDetailsLoading():
return orderDetailsLoading(_that);case _OrderDetailsSuccess():
return orderDetailsSuccess(_that);case _OrderDetailsError():
return orderDetailsError(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( _OrdersLoading value)?  ordersLoading,TResult? Function( _OrdersSuccess value)?  ordersSuccess,TResult? Function( _OrdersError value)?  ordersError,TResult? Function( _OrderDetailsLoading value)?  orderDetailsLoading,TResult? Function( _OrderDetailsSuccess value)?  orderDetailsSuccess,TResult? Function( _OrderDetailsError value)?  orderDetailsError,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _OrdersLoading() when ordersLoading != null:
return ordersLoading(_that);case _OrdersSuccess() when ordersSuccess != null:
return ordersSuccess(_that);case _OrdersError() when ordersError != null:
return ordersError(_that);case _OrderDetailsLoading() when orderDetailsLoading != null:
return orderDetailsLoading(_that);case _OrderDetailsSuccess() when orderDetailsSuccess != null:
return orderDetailsSuccess(_that);case _OrderDetailsError() when orderDetailsError != null:
return orderDetailsError(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  ordersLoading,TResult Function( ListOrdersResponseModel data)?  ordersSuccess,TResult Function( String message)?  ordersError,TResult Function()?  orderDetailsLoading,TResult Function( GetOrderDetailsResponseModel data)?  orderDetailsSuccess,TResult Function( String message)?  orderDetailsError,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _OrdersLoading() when ordersLoading != null:
return ordersLoading();case _OrdersSuccess() when ordersSuccess != null:
return ordersSuccess(_that.data);case _OrdersError() when ordersError != null:
return ordersError(_that.message);case _OrderDetailsLoading() when orderDetailsLoading != null:
return orderDetailsLoading();case _OrderDetailsSuccess() when orderDetailsSuccess != null:
return orderDetailsSuccess(_that.data);case _OrderDetailsError() when orderDetailsError != null:
return orderDetailsError(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  ordersLoading,required TResult Function( ListOrdersResponseModel data)  ordersSuccess,required TResult Function( String message)  ordersError,required TResult Function()  orderDetailsLoading,required TResult Function( GetOrderDetailsResponseModel data)  orderDetailsSuccess,required TResult Function( String message)  orderDetailsError,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _OrdersLoading():
return ordersLoading();case _OrdersSuccess():
return ordersSuccess(_that.data);case _OrdersError():
return ordersError(_that.message);case _OrderDetailsLoading():
return orderDetailsLoading();case _OrderDetailsSuccess():
return orderDetailsSuccess(_that.data);case _OrderDetailsError():
return orderDetailsError(_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  ordersLoading,TResult? Function( ListOrdersResponseModel data)?  ordersSuccess,TResult? Function( String message)?  ordersError,TResult? Function()?  orderDetailsLoading,TResult? Function( GetOrderDetailsResponseModel data)?  orderDetailsSuccess,TResult? Function( String message)?  orderDetailsError,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _OrdersLoading() when ordersLoading != null:
return ordersLoading();case _OrdersSuccess() when ordersSuccess != null:
return ordersSuccess(_that.data);case _OrdersError() when ordersError != null:
return ordersError(_that.message);case _OrderDetailsLoading() when orderDetailsLoading != null:
return orderDetailsLoading();case _OrderDetailsSuccess() when orderDetailsSuccess != null:
return orderDetailsSuccess(_that.data);case _OrderDetailsError() when orderDetailsError != null:
return orderDetailsError(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements OrdersState {
  const _Initial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OrdersState.initial()';
}


}




/// @nodoc


class _OrdersLoading implements OrdersState {
  const _OrdersLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrdersLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OrdersState.ordersLoading()';
}


}




/// @nodoc


class _OrdersSuccess implements OrdersState {
  const _OrdersSuccess(this.data);
  

 final  ListOrdersResponseModel data;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrdersSuccessCopyWith<_OrdersSuccess> get copyWith => __$OrdersSuccessCopyWithImpl<_OrdersSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrdersSuccess&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode => Object.hash(runtimeType,data);

@override
String toString() {
  return 'OrdersState.ordersSuccess(data: $data)';
}


}

/// @nodoc
abstract mixin class _$OrdersSuccessCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory _$OrdersSuccessCopyWith(_OrdersSuccess value, $Res Function(_OrdersSuccess) _then) = __$OrdersSuccessCopyWithImpl;
@useResult
$Res call({
 ListOrdersResponseModel data
});




}
/// @nodoc
class __$OrdersSuccessCopyWithImpl<$Res>
    implements _$OrdersSuccessCopyWith<$Res> {
  __$OrdersSuccessCopyWithImpl(this._self, this._then);

  final _OrdersSuccess _self;
  final $Res Function(_OrdersSuccess) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(_OrdersSuccess(
null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ListOrdersResponseModel,
  ));
}


}

/// @nodoc


class _OrdersError implements OrdersState {
  const _OrdersError(this.message);
  

 final  String message;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrdersErrorCopyWith<_OrdersError> get copyWith => __$OrdersErrorCopyWithImpl<_OrdersError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrdersError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'OrdersState.ordersError(message: $message)';
}


}

/// @nodoc
abstract mixin class _$OrdersErrorCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory _$OrdersErrorCopyWith(_OrdersError value, $Res Function(_OrdersError) _then) = __$OrdersErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class __$OrdersErrorCopyWithImpl<$Res>
    implements _$OrdersErrorCopyWith<$Res> {
  __$OrdersErrorCopyWithImpl(this._self, this._then);

  final _OrdersError _self;
  final $Res Function(_OrdersError) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_OrdersError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _OrderDetailsLoading implements OrdersState {
  const _OrderDetailsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderDetailsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OrdersState.orderDetailsLoading()';
}


}




/// @nodoc


class _OrderDetailsSuccess implements OrdersState {
  const _OrderDetailsSuccess(this.data);
  

 final  GetOrderDetailsResponseModel data;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderDetailsSuccessCopyWith<_OrderDetailsSuccess> get copyWith => __$OrderDetailsSuccessCopyWithImpl<_OrderDetailsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderDetailsSuccess&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode => Object.hash(runtimeType,data);

@override
String toString() {
  return 'OrdersState.orderDetailsSuccess(data: $data)';
}


}

/// @nodoc
abstract mixin class _$OrderDetailsSuccessCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory _$OrderDetailsSuccessCopyWith(_OrderDetailsSuccess value, $Res Function(_OrderDetailsSuccess) _then) = __$OrderDetailsSuccessCopyWithImpl;
@useResult
$Res call({
 GetOrderDetailsResponseModel data
});




}
/// @nodoc
class __$OrderDetailsSuccessCopyWithImpl<$Res>
    implements _$OrderDetailsSuccessCopyWith<$Res> {
  __$OrderDetailsSuccessCopyWithImpl(this._self, this._then);

  final _OrderDetailsSuccess _self;
  final $Res Function(_OrderDetailsSuccess) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(_OrderDetailsSuccess(
null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetOrderDetailsResponseModel,
  ));
}


}

/// @nodoc


class _OrderDetailsError implements OrdersState {
  const _OrderDetailsError(this.message);
  

 final  String message;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderDetailsErrorCopyWith<_OrderDetailsError> get copyWith => __$OrderDetailsErrorCopyWithImpl<_OrderDetailsError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderDetailsError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'OrdersState.orderDetailsError(message: $message)';
}


}

/// @nodoc
abstract mixin class _$OrderDetailsErrorCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory _$OrderDetailsErrorCopyWith(_OrderDetailsError value, $Res Function(_OrderDetailsError) _then) = __$OrderDetailsErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class __$OrderDetailsErrorCopyWithImpl<$Res>
    implements _$OrderDetailsErrorCopyWith<$Res> {
  __$OrderDetailsErrorCopyWithImpl(this._self, this._then);

  final _OrderDetailsError _self;
  final $Res Function(_OrderDetailsError) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_OrderDetailsError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
