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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( OrdersStatsLoading value)?  statsLoading,TResult Function( OrdersStatsSuccess value)?  statsSuccess,TResult Function( OrdersStatsError value)?  statsError,TResult Function( OrderDetailLoading value)?  detailLoading,TResult Function( OrderDetailSuccess value)?  detailSuccess,TResult Function( OrderDetailError value)?  detailError,TResult Function( OrderUpdateLoading value)?  updateLoading,TResult Function( OrderUpdateSuccess value)?  updateSuccess,TResult Function( OrderUpdateError value)?  updateError,TResult Function( OrderNoteLoading value)?  noteLoading,TResult Function( OrderNoteSuccess value)?  noteSuccess,TResult Function( OrderNoteError value)?  noteError,TResult Function( VendorOrdersLoading value)?  vendorOrdersLoading,TResult Function( VendorOrdersSuccess value)?  vendorOrdersSuccess,TResult Function( VendorOrdersError value)?  vendorOrdersError,TResult Function( VendorOrderDetailLoading value)?  vendorOrderDetailLoading,TResult Function( VendorOrderDetailSuccess value)?  vendorOrderDetailSuccess,TResult Function( VendorOrderDetailError value)?  vendorOrderDetailError,TResult Function( VendorOrderStatusLoading value)?  vendorOrderStatusLoading,TResult Function( VendorOrderStatusSuccess value)?  vendorOrderStatusSuccess,TResult Function( VendorOrderStatusError value)?  vendorOrderStatusError,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case OrdersStatsLoading() when statsLoading != null:
return statsLoading(_that);case OrdersStatsSuccess() when statsSuccess != null:
return statsSuccess(_that);case OrdersStatsError() when statsError != null:
return statsError(_that);case OrderDetailLoading() when detailLoading != null:
return detailLoading(_that);case OrderDetailSuccess() when detailSuccess != null:
return detailSuccess(_that);case OrderDetailError() when detailError != null:
return detailError(_that);case OrderUpdateLoading() when updateLoading != null:
return updateLoading(_that);case OrderUpdateSuccess() when updateSuccess != null:
return updateSuccess(_that);case OrderUpdateError() when updateError != null:
return updateError(_that);case OrderNoteLoading() when noteLoading != null:
return noteLoading(_that);case OrderNoteSuccess() when noteSuccess != null:
return noteSuccess(_that);case OrderNoteError() when noteError != null:
return noteError(_that);case VendorOrdersLoading() when vendorOrdersLoading != null:
return vendorOrdersLoading(_that);case VendorOrdersSuccess() when vendorOrdersSuccess != null:
return vendorOrdersSuccess(_that);case VendorOrdersError() when vendorOrdersError != null:
return vendorOrdersError(_that);case VendorOrderDetailLoading() when vendorOrderDetailLoading != null:
return vendorOrderDetailLoading(_that);case VendorOrderDetailSuccess() when vendorOrderDetailSuccess != null:
return vendorOrderDetailSuccess(_that);case VendorOrderDetailError() when vendorOrderDetailError != null:
return vendorOrderDetailError(_that);case VendorOrderStatusLoading() when vendorOrderStatusLoading != null:
return vendorOrderStatusLoading(_that);case VendorOrderStatusSuccess() when vendorOrderStatusSuccess != null:
return vendorOrderStatusSuccess(_that);case VendorOrderStatusError() when vendorOrderStatusError != null:
return vendorOrderStatusError(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( OrdersStatsLoading value)  statsLoading,required TResult Function( OrdersStatsSuccess value)  statsSuccess,required TResult Function( OrdersStatsError value)  statsError,required TResult Function( OrderDetailLoading value)  detailLoading,required TResult Function( OrderDetailSuccess value)  detailSuccess,required TResult Function( OrderDetailError value)  detailError,required TResult Function( OrderUpdateLoading value)  updateLoading,required TResult Function( OrderUpdateSuccess value)  updateSuccess,required TResult Function( OrderUpdateError value)  updateError,required TResult Function( OrderNoteLoading value)  noteLoading,required TResult Function( OrderNoteSuccess value)  noteSuccess,required TResult Function( OrderNoteError value)  noteError,required TResult Function( VendorOrdersLoading value)  vendorOrdersLoading,required TResult Function( VendorOrdersSuccess value)  vendorOrdersSuccess,required TResult Function( VendorOrdersError value)  vendorOrdersError,required TResult Function( VendorOrderDetailLoading value)  vendorOrderDetailLoading,required TResult Function( VendorOrderDetailSuccess value)  vendorOrderDetailSuccess,required TResult Function( VendorOrderDetailError value)  vendorOrderDetailError,required TResult Function( VendorOrderStatusLoading value)  vendorOrderStatusLoading,required TResult Function( VendorOrderStatusSuccess value)  vendorOrderStatusSuccess,required TResult Function( VendorOrderStatusError value)  vendorOrderStatusError,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case OrdersStatsLoading():
return statsLoading(_that);case OrdersStatsSuccess():
return statsSuccess(_that);case OrdersStatsError():
return statsError(_that);case OrderDetailLoading():
return detailLoading(_that);case OrderDetailSuccess():
return detailSuccess(_that);case OrderDetailError():
return detailError(_that);case OrderUpdateLoading():
return updateLoading(_that);case OrderUpdateSuccess():
return updateSuccess(_that);case OrderUpdateError():
return updateError(_that);case OrderNoteLoading():
return noteLoading(_that);case OrderNoteSuccess():
return noteSuccess(_that);case OrderNoteError():
return noteError(_that);case VendorOrdersLoading():
return vendorOrdersLoading(_that);case VendorOrdersSuccess():
return vendorOrdersSuccess(_that);case VendorOrdersError():
return vendorOrdersError(_that);case VendorOrderDetailLoading():
return vendorOrderDetailLoading(_that);case VendorOrderDetailSuccess():
return vendorOrderDetailSuccess(_that);case VendorOrderDetailError():
return vendorOrderDetailError(_that);case VendorOrderStatusLoading():
return vendorOrderStatusLoading(_that);case VendorOrderStatusSuccess():
return vendorOrderStatusSuccess(_that);case VendorOrderStatusError():
return vendorOrderStatusError(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( OrdersStatsLoading value)?  statsLoading,TResult? Function( OrdersStatsSuccess value)?  statsSuccess,TResult? Function( OrdersStatsError value)?  statsError,TResult? Function( OrderDetailLoading value)?  detailLoading,TResult? Function( OrderDetailSuccess value)?  detailSuccess,TResult? Function( OrderDetailError value)?  detailError,TResult? Function( OrderUpdateLoading value)?  updateLoading,TResult? Function( OrderUpdateSuccess value)?  updateSuccess,TResult? Function( OrderUpdateError value)?  updateError,TResult? Function( OrderNoteLoading value)?  noteLoading,TResult? Function( OrderNoteSuccess value)?  noteSuccess,TResult? Function( OrderNoteError value)?  noteError,TResult? Function( VendorOrdersLoading value)?  vendorOrdersLoading,TResult? Function( VendorOrdersSuccess value)?  vendorOrdersSuccess,TResult? Function( VendorOrdersError value)?  vendorOrdersError,TResult? Function( VendorOrderDetailLoading value)?  vendorOrderDetailLoading,TResult? Function( VendorOrderDetailSuccess value)?  vendorOrderDetailSuccess,TResult? Function( VendorOrderDetailError value)?  vendorOrderDetailError,TResult? Function( VendorOrderStatusLoading value)?  vendorOrderStatusLoading,TResult? Function( VendorOrderStatusSuccess value)?  vendorOrderStatusSuccess,TResult? Function( VendorOrderStatusError value)?  vendorOrderStatusError,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case OrdersStatsLoading() when statsLoading != null:
return statsLoading(_that);case OrdersStatsSuccess() when statsSuccess != null:
return statsSuccess(_that);case OrdersStatsError() when statsError != null:
return statsError(_that);case OrderDetailLoading() when detailLoading != null:
return detailLoading(_that);case OrderDetailSuccess() when detailSuccess != null:
return detailSuccess(_that);case OrderDetailError() when detailError != null:
return detailError(_that);case OrderUpdateLoading() when updateLoading != null:
return updateLoading(_that);case OrderUpdateSuccess() when updateSuccess != null:
return updateSuccess(_that);case OrderUpdateError() when updateError != null:
return updateError(_that);case OrderNoteLoading() when noteLoading != null:
return noteLoading(_that);case OrderNoteSuccess() when noteSuccess != null:
return noteSuccess(_that);case OrderNoteError() when noteError != null:
return noteError(_that);case VendorOrdersLoading() when vendorOrdersLoading != null:
return vendorOrdersLoading(_that);case VendorOrdersSuccess() when vendorOrdersSuccess != null:
return vendorOrdersSuccess(_that);case VendorOrdersError() when vendorOrdersError != null:
return vendorOrdersError(_that);case VendorOrderDetailLoading() when vendorOrderDetailLoading != null:
return vendorOrderDetailLoading(_that);case VendorOrderDetailSuccess() when vendorOrderDetailSuccess != null:
return vendorOrderDetailSuccess(_that);case VendorOrderDetailError() when vendorOrderDetailError != null:
return vendorOrderDetailError(_that);case VendorOrderStatusLoading() when vendorOrderStatusLoading != null:
return vendorOrderStatusLoading(_that);case VendorOrderStatusSuccess() when vendorOrderStatusSuccess != null:
return vendorOrderStatusSuccess(_that);case VendorOrderStatusError() when vendorOrderStatusError != null:
return vendorOrderStatusError(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  statsLoading,TResult Function( OrderStatsModel stats)?  statsSuccess,TResult Function( String message)?  statsError,TResult Function()?  detailLoading,TResult Function( OrderDetailModel order)?  detailSuccess,TResult Function( String message)?  detailError,TResult Function()?  updateLoading,TResult Function( UpdateOrderStatusResponseModel result)?  updateSuccess,TResult Function( String message)?  updateError,TResult Function()?  noteLoading,TResult Function()?  noteSuccess,TResult Function( String message)?  noteError,TResult Function()?  vendorOrdersLoading,TResult Function( List<VendorOrderListItem> orders,  PaginationModel pagination)?  vendorOrdersSuccess,TResult Function( String message)?  vendorOrdersError,TResult Function()?  vendorOrderDetailLoading,TResult Function( VendorOrderDetailModel order)?  vendorOrderDetailSuccess,TResult Function( String message)?  vendorOrderDetailError,TResult Function()?  vendorOrderStatusLoading,TResult Function()?  vendorOrderStatusSuccess,TResult Function( String message)?  vendorOrderStatusError,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case OrdersStatsLoading() when statsLoading != null:
return statsLoading();case OrdersStatsSuccess() when statsSuccess != null:
return statsSuccess(_that.stats);case OrdersStatsError() when statsError != null:
return statsError(_that.message);case OrderDetailLoading() when detailLoading != null:
return detailLoading();case OrderDetailSuccess() when detailSuccess != null:
return detailSuccess(_that.order);case OrderDetailError() when detailError != null:
return detailError(_that.message);case OrderUpdateLoading() when updateLoading != null:
return updateLoading();case OrderUpdateSuccess() when updateSuccess != null:
return updateSuccess(_that.result);case OrderUpdateError() when updateError != null:
return updateError(_that.message);case OrderNoteLoading() when noteLoading != null:
return noteLoading();case OrderNoteSuccess() when noteSuccess != null:
return noteSuccess();case OrderNoteError() when noteError != null:
return noteError(_that.message);case VendorOrdersLoading() when vendorOrdersLoading != null:
return vendorOrdersLoading();case VendorOrdersSuccess() when vendorOrdersSuccess != null:
return vendorOrdersSuccess(_that.orders,_that.pagination);case VendorOrdersError() when vendorOrdersError != null:
return vendorOrdersError(_that.message);case VendorOrderDetailLoading() when vendorOrderDetailLoading != null:
return vendorOrderDetailLoading();case VendorOrderDetailSuccess() when vendorOrderDetailSuccess != null:
return vendorOrderDetailSuccess(_that.order);case VendorOrderDetailError() when vendorOrderDetailError != null:
return vendorOrderDetailError(_that.message);case VendorOrderStatusLoading() when vendorOrderStatusLoading != null:
return vendorOrderStatusLoading();case VendorOrderStatusSuccess() when vendorOrderStatusSuccess != null:
return vendorOrderStatusSuccess();case VendorOrderStatusError() when vendorOrderStatusError != null:
return vendorOrderStatusError(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  statsLoading,required TResult Function( OrderStatsModel stats)  statsSuccess,required TResult Function( String message)  statsError,required TResult Function()  detailLoading,required TResult Function( OrderDetailModel order)  detailSuccess,required TResult Function( String message)  detailError,required TResult Function()  updateLoading,required TResult Function( UpdateOrderStatusResponseModel result)  updateSuccess,required TResult Function( String message)  updateError,required TResult Function()  noteLoading,required TResult Function()  noteSuccess,required TResult Function( String message)  noteError,required TResult Function()  vendorOrdersLoading,required TResult Function( List<VendorOrderListItem> orders,  PaginationModel pagination)  vendorOrdersSuccess,required TResult Function( String message)  vendorOrdersError,required TResult Function()  vendorOrderDetailLoading,required TResult Function( VendorOrderDetailModel order)  vendorOrderDetailSuccess,required TResult Function( String message)  vendorOrderDetailError,required TResult Function()  vendorOrderStatusLoading,required TResult Function()  vendorOrderStatusSuccess,required TResult Function( String message)  vendorOrderStatusError,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case OrdersStatsLoading():
return statsLoading();case OrdersStatsSuccess():
return statsSuccess(_that.stats);case OrdersStatsError():
return statsError(_that.message);case OrderDetailLoading():
return detailLoading();case OrderDetailSuccess():
return detailSuccess(_that.order);case OrderDetailError():
return detailError(_that.message);case OrderUpdateLoading():
return updateLoading();case OrderUpdateSuccess():
return updateSuccess(_that.result);case OrderUpdateError():
return updateError(_that.message);case OrderNoteLoading():
return noteLoading();case OrderNoteSuccess():
return noteSuccess();case OrderNoteError():
return noteError(_that.message);case VendorOrdersLoading():
return vendorOrdersLoading();case VendorOrdersSuccess():
return vendorOrdersSuccess(_that.orders,_that.pagination);case VendorOrdersError():
return vendorOrdersError(_that.message);case VendorOrderDetailLoading():
return vendorOrderDetailLoading();case VendorOrderDetailSuccess():
return vendorOrderDetailSuccess(_that.order);case VendorOrderDetailError():
return vendorOrderDetailError(_that.message);case VendorOrderStatusLoading():
return vendorOrderStatusLoading();case VendorOrderStatusSuccess():
return vendorOrderStatusSuccess();case VendorOrderStatusError():
return vendorOrderStatusError(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  statsLoading,TResult? Function( OrderStatsModel stats)?  statsSuccess,TResult? Function( String message)?  statsError,TResult? Function()?  detailLoading,TResult? Function( OrderDetailModel order)?  detailSuccess,TResult? Function( String message)?  detailError,TResult? Function()?  updateLoading,TResult? Function( UpdateOrderStatusResponseModel result)?  updateSuccess,TResult? Function( String message)?  updateError,TResult? Function()?  noteLoading,TResult? Function()?  noteSuccess,TResult? Function( String message)?  noteError,TResult? Function()?  vendorOrdersLoading,TResult? Function( List<VendorOrderListItem> orders,  PaginationModel pagination)?  vendorOrdersSuccess,TResult? Function( String message)?  vendorOrdersError,TResult? Function()?  vendorOrderDetailLoading,TResult? Function( VendorOrderDetailModel order)?  vendorOrderDetailSuccess,TResult? Function( String message)?  vendorOrderDetailError,TResult? Function()?  vendorOrderStatusLoading,TResult? Function()?  vendorOrderStatusSuccess,TResult? Function( String message)?  vendorOrderStatusError,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case OrdersStatsLoading() when statsLoading != null:
return statsLoading();case OrdersStatsSuccess() when statsSuccess != null:
return statsSuccess(_that.stats);case OrdersStatsError() when statsError != null:
return statsError(_that.message);case OrderDetailLoading() when detailLoading != null:
return detailLoading();case OrderDetailSuccess() when detailSuccess != null:
return detailSuccess(_that.order);case OrderDetailError() when detailError != null:
return detailError(_that.message);case OrderUpdateLoading() when updateLoading != null:
return updateLoading();case OrderUpdateSuccess() when updateSuccess != null:
return updateSuccess(_that.result);case OrderUpdateError() when updateError != null:
return updateError(_that.message);case OrderNoteLoading() when noteLoading != null:
return noteLoading();case OrderNoteSuccess() when noteSuccess != null:
return noteSuccess();case OrderNoteError() when noteError != null:
return noteError(_that.message);case VendorOrdersLoading() when vendorOrdersLoading != null:
return vendorOrdersLoading();case VendorOrdersSuccess() when vendorOrdersSuccess != null:
return vendorOrdersSuccess(_that.orders,_that.pagination);case VendorOrdersError() when vendorOrdersError != null:
return vendorOrdersError(_that.message);case VendorOrderDetailLoading() when vendorOrderDetailLoading != null:
return vendorOrderDetailLoading();case VendorOrderDetailSuccess() when vendorOrderDetailSuccess != null:
return vendorOrderDetailSuccess(_that.order);case VendorOrderDetailError() when vendorOrderDetailError != null:
return vendorOrderDetailError(_that.message);case VendorOrderStatusLoading() when vendorOrderStatusLoading != null:
return vendorOrderStatusLoading();case VendorOrderStatusSuccess() when vendorOrderStatusSuccess != null:
return vendorOrderStatusSuccess();case VendorOrderStatusError() when vendorOrderStatusError != null:
return vendorOrderStatusError(_that.message);case _:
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


class OrdersStatsLoading implements OrdersState {
  const OrdersStatsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrdersStatsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OrdersState.statsLoading()';
}


}




/// @nodoc


class OrdersStatsSuccess implements OrdersState {
  const OrdersStatsSuccess(this.stats);
  

 final  OrderStatsModel stats;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrdersStatsSuccessCopyWith<OrdersStatsSuccess> get copyWith => _$OrdersStatsSuccessCopyWithImpl<OrdersStatsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrdersStatsSuccess&&(identical(other.stats, stats) || other.stats == stats));
}


@override
int get hashCode => Object.hash(runtimeType,stats);

@override
String toString() {
  return 'OrdersState.statsSuccess(stats: $stats)';
}


}

/// @nodoc
abstract mixin class $OrdersStatsSuccessCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory $OrdersStatsSuccessCopyWith(OrdersStatsSuccess value, $Res Function(OrdersStatsSuccess) _then) = _$OrdersStatsSuccessCopyWithImpl;
@useResult
$Res call({
 OrderStatsModel stats
});




}
/// @nodoc
class _$OrdersStatsSuccessCopyWithImpl<$Res>
    implements $OrdersStatsSuccessCopyWith<$Res> {
  _$OrdersStatsSuccessCopyWithImpl(this._self, this._then);

  final OrdersStatsSuccess _self;
  final $Res Function(OrdersStatsSuccess) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? stats = null,}) {
  return _then(OrdersStatsSuccess(
null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as OrderStatsModel,
  ));
}


}

/// @nodoc


class OrdersStatsError implements OrdersState {
  const OrdersStatsError({required this.message});
  

 final  String message;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrdersStatsErrorCopyWith<OrdersStatsError> get copyWith => _$OrdersStatsErrorCopyWithImpl<OrdersStatsError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrdersStatsError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'OrdersState.statsError(message: $message)';
}


}

/// @nodoc
abstract mixin class $OrdersStatsErrorCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory $OrdersStatsErrorCopyWith(OrdersStatsError value, $Res Function(OrdersStatsError) _then) = _$OrdersStatsErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$OrdersStatsErrorCopyWithImpl<$Res>
    implements $OrdersStatsErrorCopyWith<$Res> {
  _$OrdersStatsErrorCopyWithImpl(this._self, this._then);

  final OrdersStatsError _self;
  final $Res Function(OrdersStatsError) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(OrdersStatsError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class OrderDetailLoading implements OrdersState {
  const OrderDetailLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderDetailLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OrdersState.detailLoading()';
}


}




/// @nodoc


class OrderDetailSuccess implements OrdersState {
  const OrderDetailSuccess(this.order);
  

 final  OrderDetailModel order;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderDetailSuccessCopyWith<OrderDetailSuccess> get copyWith => _$OrderDetailSuccessCopyWithImpl<OrderDetailSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderDetailSuccess&&(identical(other.order, order) || other.order == order));
}


@override
int get hashCode => Object.hash(runtimeType,order);

@override
String toString() {
  return 'OrdersState.detailSuccess(order: $order)';
}


}

/// @nodoc
abstract mixin class $OrderDetailSuccessCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory $OrderDetailSuccessCopyWith(OrderDetailSuccess value, $Res Function(OrderDetailSuccess) _then) = _$OrderDetailSuccessCopyWithImpl;
@useResult
$Res call({
 OrderDetailModel order
});




}
/// @nodoc
class _$OrderDetailSuccessCopyWithImpl<$Res>
    implements $OrderDetailSuccessCopyWith<$Res> {
  _$OrderDetailSuccessCopyWithImpl(this._self, this._then);

  final OrderDetailSuccess _self;
  final $Res Function(OrderDetailSuccess) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? order = null,}) {
  return _then(OrderDetailSuccess(
null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as OrderDetailModel,
  ));
}


}

/// @nodoc


class OrderDetailError implements OrdersState {
  const OrderDetailError({required this.message});
  

 final  String message;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderDetailErrorCopyWith<OrderDetailError> get copyWith => _$OrderDetailErrorCopyWithImpl<OrderDetailError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderDetailError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'OrdersState.detailError(message: $message)';
}


}

/// @nodoc
abstract mixin class $OrderDetailErrorCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory $OrderDetailErrorCopyWith(OrderDetailError value, $Res Function(OrderDetailError) _then) = _$OrderDetailErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$OrderDetailErrorCopyWithImpl<$Res>
    implements $OrderDetailErrorCopyWith<$Res> {
  _$OrderDetailErrorCopyWithImpl(this._self, this._then);

  final OrderDetailError _self;
  final $Res Function(OrderDetailError) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(OrderDetailError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class OrderUpdateLoading implements OrdersState {
  const OrderUpdateLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderUpdateLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OrdersState.updateLoading()';
}


}




/// @nodoc


class OrderUpdateSuccess implements OrdersState {
  const OrderUpdateSuccess(this.result);
  

 final  UpdateOrderStatusResponseModel result;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderUpdateSuccessCopyWith<OrderUpdateSuccess> get copyWith => _$OrderUpdateSuccessCopyWithImpl<OrderUpdateSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderUpdateSuccess&&(identical(other.result, result) || other.result == result));
}


@override
int get hashCode => Object.hash(runtimeType,result);

@override
String toString() {
  return 'OrdersState.updateSuccess(result: $result)';
}


}

/// @nodoc
abstract mixin class $OrderUpdateSuccessCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory $OrderUpdateSuccessCopyWith(OrderUpdateSuccess value, $Res Function(OrderUpdateSuccess) _then) = _$OrderUpdateSuccessCopyWithImpl;
@useResult
$Res call({
 UpdateOrderStatusResponseModel result
});




}
/// @nodoc
class _$OrderUpdateSuccessCopyWithImpl<$Res>
    implements $OrderUpdateSuccessCopyWith<$Res> {
  _$OrderUpdateSuccessCopyWithImpl(this._self, this._then);

  final OrderUpdateSuccess _self;
  final $Res Function(OrderUpdateSuccess) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? result = null,}) {
  return _then(OrderUpdateSuccess(
null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as UpdateOrderStatusResponseModel,
  ));
}


}

/// @nodoc


class OrderUpdateError implements OrdersState {
  const OrderUpdateError({required this.message});
  

 final  String message;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderUpdateErrorCopyWith<OrderUpdateError> get copyWith => _$OrderUpdateErrorCopyWithImpl<OrderUpdateError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderUpdateError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'OrdersState.updateError(message: $message)';
}


}

/// @nodoc
abstract mixin class $OrderUpdateErrorCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory $OrderUpdateErrorCopyWith(OrderUpdateError value, $Res Function(OrderUpdateError) _then) = _$OrderUpdateErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$OrderUpdateErrorCopyWithImpl<$Res>
    implements $OrderUpdateErrorCopyWith<$Res> {
  _$OrderUpdateErrorCopyWithImpl(this._self, this._then);

  final OrderUpdateError _self;
  final $Res Function(OrderUpdateError) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(OrderUpdateError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class OrderNoteLoading implements OrdersState {
  const OrderNoteLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderNoteLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OrdersState.noteLoading()';
}


}




/// @nodoc


class OrderNoteSuccess implements OrdersState {
  const OrderNoteSuccess();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderNoteSuccess);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OrdersState.noteSuccess()';
}


}




/// @nodoc


class OrderNoteError implements OrdersState {
  const OrderNoteError({required this.message});
  

 final  String message;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderNoteErrorCopyWith<OrderNoteError> get copyWith => _$OrderNoteErrorCopyWithImpl<OrderNoteError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderNoteError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'OrdersState.noteError(message: $message)';
}


}

/// @nodoc
abstract mixin class $OrderNoteErrorCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory $OrderNoteErrorCopyWith(OrderNoteError value, $Res Function(OrderNoteError) _then) = _$OrderNoteErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$OrderNoteErrorCopyWithImpl<$Res>
    implements $OrderNoteErrorCopyWith<$Res> {
  _$OrderNoteErrorCopyWithImpl(this._self, this._then);

  final OrderNoteError _self;
  final $Res Function(OrderNoteError) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(OrderNoteError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class VendorOrdersLoading implements OrdersState {
  const VendorOrdersLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorOrdersLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OrdersState.vendorOrdersLoading()';
}


}




/// @nodoc


class VendorOrdersSuccess implements OrdersState {
  const VendorOrdersSuccess(final  List<VendorOrderListItem> orders, this.pagination): _orders = orders;
  

 final  List<VendorOrderListItem> _orders;
 List<VendorOrderListItem> get orders {
  if (_orders is EqualUnmodifiableListView) return _orders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_orders);
}

 final  PaginationModel pagination;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VendorOrdersSuccessCopyWith<VendorOrdersSuccess> get copyWith => _$VendorOrdersSuccessCopyWithImpl<VendorOrdersSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorOrdersSuccess&&const DeepCollectionEquality().equals(other._orders, _orders)&&(identical(other.pagination, pagination) || other.pagination == pagination));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_orders),pagination);

@override
String toString() {
  return 'OrdersState.vendorOrdersSuccess(orders: $orders, pagination: $pagination)';
}


}

/// @nodoc
abstract mixin class $VendorOrdersSuccessCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory $VendorOrdersSuccessCopyWith(VendorOrdersSuccess value, $Res Function(VendorOrdersSuccess) _then) = _$VendorOrdersSuccessCopyWithImpl;
@useResult
$Res call({
 List<VendorOrderListItem> orders, PaginationModel pagination
});




}
/// @nodoc
class _$VendorOrdersSuccessCopyWithImpl<$Res>
    implements $VendorOrdersSuccessCopyWith<$Res> {
  _$VendorOrdersSuccessCopyWithImpl(this._self, this._then);

  final VendorOrdersSuccess _self;
  final $Res Function(VendorOrdersSuccess) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? orders = null,Object? pagination = null,}) {
  return _then(VendorOrdersSuccess(
null == orders ? _self._orders : orders // ignore: cast_nullable_to_non_nullable
as List<VendorOrderListItem>,null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as PaginationModel,
  ));
}


}

/// @nodoc


class VendorOrdersError implements OrdersState {
  const VendorOrdersError({required this.message});
  

 final  String message;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VendorOrdersErrorCopyWith<VendorOrdersError> get copyWith => _$VendorOrdersErrorCopyWithImpl<VendorOrdersError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorOrdersError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'OrdersState.vendorOrdersError(message: $message)';
}


}

/// @nodoc
abstract mixin class $VendorOrdersErrorCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory $VendorOrdersErrorCopyWith(VendorOrdersError value, $Res Function(VendorOrdersError) _then) = _$VendorOrdersErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$VendorOrdersErrorCopyWithImpl<$Res>
    implements $VendorOrdersErrorCopyWith<$Res> {
  _$VendorOrdersErrorCopyWithImpl(this._self, this._then);

  final VendorOrdersError _self;
  final $Res Function(VendorOrdersError) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(VendorOrdersError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class VendorOrderDetailLoading implements OrdersState {
  const VendorOrderDetailLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorOrderDetailLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OrdersState.vendorOrderDetailLoading()';
}


}




/// @nodoc


class VendorOrderDetailSuccess implements OrdersState {
  const VendorOrderDetailSuccess(this.order);
  

 final  VendorOrderDetailModel order;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VendorOrderDetailSuccessCopyWith<VendorOrderDetailSuccess> get copyWith => _$VendorOrderDetailSuccessCopyWithImpl<VendorOrderDetailSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorOrderDetailSuccess&&(identical(other.order, order) || other.order == order));
}


@override
int get hashCode => Object.hash(runtimeType,order);

@override
String toString() {
  return 'OrdersState.vendorOrderDetailSuccess(order: $order)';
}


}

/// @nodoc
abstract mixin class $VendorOrderDetailSuccessCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory $VendorOrderDetailSuccessCopyWith(VendorOrderDetailSuccess value, $Res Function(VendorOrderDetailSuccess) _then) = _$VendorOrderDetailSuccessCopyWithImpl;
@useResult
$Res call({
 VendorOrderDetailModel order
});




}
/// @nodoc
class _$VendorOrderDetailSuccessCopyWithImpl<$Res>
    implements $VendorOrderDetailSuccessCopyWith<$Res> {
  _$VendorOrderDetailSuccessCopyWithImpl(this._self, this._then);

  final VendorOrderDetailSuccess _self;
  final $Res Function(VendorOrderDetailSuccess) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? order = null,}) {
  return _then(VendorOrderDetailSuccess(
null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as VendorOrderDetailModel,
  ));
}


}

/// @nodoc


class VendorOrderDetailError implements OrdersState {
  const VendorOrderDetailError({required this.message});
  

 final  String message;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VendorOrderDetailErrorCopyWith<VendorOrderDetailError> get copyWith => _$VendorOrderDetailErrorCopyWithImpl<VendorOrderDetailError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorOrderDetailError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'OrdersState.vendorOrderDetailError(message: $message)';
}


}

/// @nodoc
abstract mixin class $VendorOrderDetailErrorCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory $VendorOrderDetailErrorCopyWith(VendorOrderDetailError value, $Res Function(VendorOrderDetailError) _then) = _$VendorOrderDetailErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$VendorOrderDetailErrorCopyWithImpl<$Res>
    implements $VendorOrderDetailErrorCopyWith<$Res> {
  _$VendorOrderDetailErrorCopyWithImpl(this._self, this._then);

  final VendorOrderDetailError _self;
  final $Res Function(VendorOrderDetailError) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(VendorOrderDetailError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class VendorOrderStatusLoading implements OrdersState {
  const VendorOrderStatusLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorOrderStatusLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OrdersState.vendorOrderStatusLoading()';
}


}




/// @nodoc


class VendorOrderStatusSuccess implements OrdersState {
  const VendorOrderStatusSuccess();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorOrderStatusSuccess);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'OrdersState.vendorOrderStatusSuccess()';
}


}




/// @nodoc


class VendorOrderStatusError implements OrdersState {
  const VendorOrderStatusError({required this.message});
  

 final  String message;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VendorOrderStatusErrorCopyWith<VendorOrderStatusError> get copyWith => _$VendorOrderStatusErrorCopyWithImpl<VendorOrderStatusError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorOrderStatusError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'OrdersState.vendorOrderStatusError(message: $message)';
}


}

/// @nodoc
abstract mixin class $VendorOrderStatusErrorCopyWith<$Res> implements $OrdersStateCopyWith<$Res> {
  factory $VendorOrderStatusErrorCopyWith(VendorOrderStatusError value, $Res Function(VendorOrderStatusError) _then) = _$VendorOrderStatusErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$VendorOrderStatusErrorCopyWithImpl<$Res>
    implements $VendorOrderStatusErrorCopyWith<$Res> {
  _$VendorOrderStatusErrorCopyWithImpl(this._self, this._then);

  final VendorOrderStatusError _self;
  final $Res Function(VendorOrderStatusError) _then;

/// Create a copy of OrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(VendorOrderStatusError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
