// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_dashboard_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminDashboardState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminDashboardState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AdminDashboardState()';
}


}

/// @nodoc
class $AdminDashboardStateCopyWith<$Res>  {
$AdminDashboardStateCopyWith(AdminDashboardState _, $Res Function(AdminDashboardState) __);
}


/// Adds pattern-matching-related methods to [AdminDashboardState].
extension AdminDashboardStatePatterns on AdminDashboardState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( AdminDashboardStatsLoading value)?  dashboardStatsLoading,TResult Function( AdminDashboardStatsSuccess value)?  dashboardStatsSuccess,TResult Function( AdminDashboardStatsError value)?  dashboardStatsError,TResult Function( AdminSalesChartLoading value)?  salesChartLoading,TResult Function( AdminSalesChartSuccess value)?  salesChartSuccess,TResult Function( AdminSalesChartError value)?  salesChartError,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case AdminDashboardStatsLoading() when dashboardStatsLoading != null:
return dashboardStatsLoading(_that);case AdminDashboardStatsSuccess() when dashboardStatsSuccess != null:
return dashboardStatsSuccess(_that);case AdminDashboardStatsError() when dashboardStatsError != null:
return dashboardStatsError(_that);case AdminSalesChartLoading() when salesChartLoading != null:
return salesChartLoading(_that);case AdminSalesChartSuccess() when salesChartSuccess != null:
return salesChartSuccess(_that);case AdminSalesChartError() when salesChartError != null:
return salesChartError(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( AdminDashboardStatsLoading value)  dashboardStatsLoading,required TResult Function( AdminDashboardStatsSuccess value)  dashboardStatsSuccess,required TResult Function( AdminDashboardStatsError value)  dashboardStatsError,required TResult Function( AdminSalesChartLoading value)  salesChartLoading,required TResult Function( AdminSalesChartSuccess value)  salesChartSuccess,required TResult Function( AdminSalesChartError value)  salesChartError,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case AdminDashboardStatsLoading():
return dashboardStatsLoading(_that);case AdminDashboardStatsSuccess():
return dashboardStatsSuccess(_that);case AdminDashboardStatsError():
return dashboardStatsError(_that);case AdminSalesChartLoading():
return salesChartLoading(_that);case AdminSalesChartSuccess():
return salesChartSuccess(_that);case AdminSalesChartError():
return salesChartError(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( AdminDashboardStatsLoading value)?  dashboardStatsLoading,TResult? Function( AdminDashboardStatsSuccess value)?  dashboardStatsSuccess,TResult? Function( AdminDashboardStatsError value)?  dashboardStatsError,TResult? Function( AdminSalesChartLoading value)?  salesChartLoading,TResult? Function( AdminSalesChartSuccess value)?  salesChartSuccess,TResult? Function( AdminSalesChartError value)?  salesChartError,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case AdminDashboardStatsLoading() when dashboardStatsLoading != null:
return dashboardStatsLoading(_that);case AdminDashboardStatsSuccess() when dashboardStatsSuccess != null:
return dashboardStatsSuccess(_that);case AdminDashboardStatsError() when dashboardStatsError != null:
return dashboardStatsError(_that);case AdminSalesChartLoading() when salesChartLoading != null:
return salesChartLoading(_that);case AdminSalesChartSuccess() when salesChartSuccess != null:
return salesChartSuccess(_that);case AdminSalesChartError() when salesChartError != null:
return salesChartError(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  dashboardStatsLoading,TResult Function( AdminDashboardStatsModel stats)?  dashboardStatsSuccess,TResult Function( String message)?  dashboardStatsError,TResult Function()?  salesChartLoading,TResult Function( SalesChartResponseModel chart)?  salesChartSuccess,TResult Function( String message)?  salesChartError,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case AdminDashboardStatsLoading() when dashboardStatsLoading != null:
return dashboardStatsLoading();case AdminDashboardStatsSuccess() when dashboardStatsSuccess != null:
return dashboardStatsSuccess(_that.stats);case AdminDashboardStatsError() when dashboardStatsError != null:
return dashboardStatsError(_that.message);case AdminSalesChartLoading() when salesChartLoading != null:
return salesChartLoading();case AdminSalesChartSuccess() when salesChartSuccess != null:
return salesChartSuccess(_that.chart);case AdminSalesChartError() when salesChartError != null:
return salesChartError(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  dashboardStatsLoading,required TResult Function( AdminDashboardStatsModel stats)  dashboardStatsSuccess,required TResult Function( String message)  dashboardStatsError,required TResult Function()  salesChartLoading,required TResult Function( SalesChartResponseModel chart)  salesChartSuccess,required TResult Function( String message)  salesChartError,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case AdminDashboardStatsLoading():
return dashboardStatsLoading();case AdminDashboardStatsSuccess():
return dashboardStatsSuccess(_that.stats);case AdminDashboardStatsError():
return dashboardStatsError(_that.message);case AdminSalesChartLoading():
return salesChartLoading();case AdminSalesChartSuccess():
return salesChartSuccess(_that.chart);case AdminSalesChartError():
return salesChartError(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  dashboardStatsLoading,TResult? Function( AdminDashboardStatsModel stats)?  dashboardStatsSuccess,TResult? Function( String message)?  dashboardStatsError,TResult? Function()?  salesChartLoading,TResult? Function( SalesChartResponseModel chart)?  salesChartSuccess,TResult? Function( String message)?  salesChartError,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case AdminDashboardStatsLoading() when dashboardStatsLoading != null:
return dashboardStatsLoading();case AdminDashboardStatsSuccess() when dashboardStatsSuccess != null:
return dashboardStatsSuccess(_that.stats);case AdminDashboardStatsError() when dashboardStatsError != null:
return dashboardStatsError(_that.message);case AdminSalesChartLoading() when salesChartLoading != null:
return salesChartLoading();case AdminSalesChartSuccess() when salesChartSuccess != null:
return salesChartSuccess(_that.chart);case AdminSalesChartError() when salesChartError != null:
return salesChartError(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements AdminDashboardState {
  const _Initial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AdminDashboardState.initial()';
}


}




/// @nodoc


class AdminDashboardStatsLoading implements AdminDashboardState {
  const AdminDashboardStatsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminDashboardStatsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AdminDashboardState.dashboardStatsLoading()';
}


}




/// @nodoc


class AdminDashboardStatsSuccess implements AdminDashboardState {
  const AdminDashboardStatsSuccess(this.stats);
  

 final  AdminDashboardStatsModel stats;

/// Create a copy of AdminDashboardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminDashboardStatsSuccessCopyWith<AdminDashboardStatsSuccess> get copyWith => _$AdminDashboardStatsSuccessCopyWithImpl<AdminDashboardStatsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminDashboardStatsSuccess&&(identical(other.stats, stats) || other.stats == stats));
}


@override
int get hashCode => Object.hash(runtimeType,stats);

@override
String toString() {
  return 'AdminDashboardState.dashboardStatsSuccess(stats: $stats)';
}


}

/// @nodoc
abstract mixin class $AdminDashboardStatsSuccessCopyWith<$Res> implements $AdminDashboardStateCopyWith<$Res> {
  factory $AdminDashboardStatsSuccessCopyWith(AdminDashboardStatsSuccess value, $Res Function(AdminDashboardStatsSuccess) _then) = _$AdminDashboardStatsSuccessCopyWithImpl;
@useResult
$Res call({
 AdminDashboardStatsModel stats
});




}
/// @nodoc
class _$AdminDashboardStatsSuccessCopyWithImpl<$Res>
    implements $AdminDashboardStatsSuccessCopyWith<$Res> {
  _$AdminDashboardStatsSuccessCopyWithImpl(this._self, this._then);

  final AdminDashboardStatsSuccess _self;
  final $Res Function(AdminDashboardStatsSuccess) _then;

/// Create a copy of AdminDashboardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? stats = null,}) {
  return _then(AdminDashboardStatsSuccess(
null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as AdminDashboardStatsModel,
  ));
}


}

/// @nodoc


class AdminDashboardStatsError implements AdminDashboardState {
  const AdminDashboardStatsError({required this.message});
  

 final  String message;

/// Create a copy of AdminDashboardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminDashboardStatsErrorCopyWith<AdminDashboardStatsError> get copyWith => _$AdminDashboardStatsErrorCopyWithImpl<AdminDashboardStatsError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminDashboardStatsError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'AdminDashboardState.dashboardStatsError(message: $message)';
}


}

/// @nodoc
abstract mixin class $AdminDashboardStatsErrorCopyWith<$Res> implements $AdminDashboardStateCopyWith<$Res> {
  factory $AdminDashboardStatsErrorCopyWith(AdminDashboardStatsError value, $Res Function(AdminDashboardStatsError) _then) = _$AdminDashboardStatsErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$AdminDashboardStatsErrorCopyWithImpl<$Res>
    implements $AdminDashboardStatsErrorCopyWith<$Res> {
  _$AdminDashboardStatsErrorCopyWithImpl(this._self, this._then);

  final AdminDashboardStatsError _self;
  final $Res Function(AdminDashboardStatsError) _then;

/// Create a copy of AdminDashboardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(AdminDashboardStatsError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AdminSalesChartLoading implements AdminDashboardState {
  const AdminSalesChartLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminSalesChartLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AdminDashboardState.salesChartLoading()';
}


}




/// @nodoc


class AdminSalesChartSuccess implements AdminDashboardState {
  const AdminSalesChartSuccess(this.chart);
  

 final  SalesChartResponseModel chart;

/// Create a copy of AdminDashboardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminSalesChartSuccessCopyWith<AdminSalesChartSuccess> get copyWith => _$AdminSalesChartSuccessCopyWithImpl<AdminSalesChartSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminSalesChartSuccess&&(identical(other.chart, chart) || other.chart == chart));
}


@override
int get hashCode => Object.hash(runtimeType,chart);

@override
String toString() {
  return 'AdminDashboardState.salesChartSuccess(chart: $chart)';
}


}

/// @nodoc
abstract mixin class $AdminSalesChartSuccessCopyWith<$Res> implements $AdminDashboardStateCopyWith<$Res> {
  factory $AdminSalesChartSuccessCopyWith(AdminSalesChartSuccess value, $Res Function(AdminSalesChartSuccess) _then) = _$AdminSalesChartSuccessCopyWithImpl;
@useResult
$Res call({
 SalesChartResponseModel chart
});




}
/// @nodoc
class _$AdminSalesChartSuccessCopyWithImpl<$Res>
    implements $AdminSalesChartSuccessCopyWith<$Res> {
  _$AdminSalesChartSuccessCopyWithImpl(this._self, this._then);

  final AdminSalesChartSuccess _self;
  final $Res Function(AdminSalesChartSuccess) _then;

/// Create a copy of AdminDashboardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? chart = null,}) {
  return _then(AdminSalesChartSuccess(
null == chart ? _self.chart : chart // ignore: cast_nullable_to_non_nullable
as SalesChartResponseModel,
  ));
}


}

/// @nodoc


class AdminSalesChartError implements AdminDashboardState {
  const AdminSalesChartError({required this.message});
  

 final  String message;

/// Create a copy of AdminDashboardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminSalesChartErrorCopyWith<AdminSalesChartError> get copyWith => _$AdminSalesChartErrorCopyWithImpl<AdminSalesChartError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminSalesChartError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'AdminDashboardState.salesChartError(message: $message)';
}


}

/// @nodoc
abstract mixin class $AdminSalesChartErrorCopyWith<$Res> implements $AdminDashboardStateCopyWith<$Res> {
  factory $AdminSalesChartErrorCopyWith(AdminSalesChartError value, $Res Function(AdminSalesChartError) _then) = _$AdminSalesChartErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$AdminSalesChartErrorCopyWithImpl<$Res>
    implements $AdminSalesChartErrorCopyWith<$Res> {
  _$AdminSalesChartErrorCopyWithImpl(this._self, this._then);

  final AdminSalesChartError _self;
  final $Res Function(AdminSalesChartError) _then;

/// Create a copy of AdminDashboardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(AdminSalesChartError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
