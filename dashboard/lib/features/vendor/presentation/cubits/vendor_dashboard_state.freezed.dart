// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vendor_dashboard_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VendorDashboardState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorDashboardState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'VendorDashboardState()';
}


}

/// @nodoc
class $VendorDashboardStateCopyWith<$Res>  {
$VendorDashboardStateCopyWith(VendorDashboardState _, $Res Function(VendorDashboardState) __);
}


/// Adds pattern-matching-related methods to [VendorDashboardState].
extension VendorDashboardStatePatterns on VendorDashboardState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( VendorBrandInitLoading value)?  brandInitLoading,TResult Function( VendorBrandInitSuccess value)?  brandInitSuccess,TResult Function( VendorBrandInitError value)?  brandInitError,TResult Function( VendorStatsLoading value)?  statsLoading,TResult Function( VendorStatsSuccess value)?  statsSuccess,TResult Function( VendorStatsError value)?  statsError,TResult Function( VendorChartLoading value)?  chartLoading,TResult Function( VendorChartSuccess value)?  chartSuccess,TResult Function( VendorChartError value)?  chartError,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case VendorBrandInitLoading() when brandInitLoading != null:
return brandInitLoading(_that);case VendorBrandInitSuccess() when brandInitSuccess != null:
return brandInitSuccess(_that);case VendorBrandInitError() when brandInitError != null:
return brandInitError(_that);case VendorStatsLoading() when statsLoading != null:
return statsLoading(_that);case VendorStatsSuccess() when statsSuccess != null:
return statsSuccess(_that);case VendorStatsError() when statsError != null:
return statsError(_that);case VendorChartLoading() when chartLoading != null:
return chartLoading(_that);case VendorChartSuccess() when chartSuccess != null:
return chartSuccess(_that);case VendorChartError() when chartError != null:
return chartError(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( VendorBrandInitLoading value)  brandInitLoading,required TResult Function( VendorBrandInitSuccess value)  brandInitSuccess,required TResult Function( VendorBrandInitError value)  brandInitError,required TResult Function( VendorStatsLoading value)  statsLoading,required TResult Function( VendorStatsSuccess value)  statsSuccess,required TResult Function( VendorStatsError value)  statsError,required TResult Function( VendorChartLoading value)  chartLoading,required TResult Function( VendorChartSuccess value)  chartSuccess,required TResult Function( VendorChartError value)  chartError,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case VendorBrandInitLoading():
return brandInitLoading(_that);case VendorBrandInitSuccess():
return brandInitSuccess(_that);case VendorBrandInitError():
return brandInitError(_that);case VendorStatsLoading():
return statsLoading(_that);case VendorStatsSuccess():
return statsSuccess(_that);case VendorStatsError():
return statsError(_that);case VendorChartLoading():
return chartLoading(_that);case VendorChartSuccess():
return chartSuccess(_that);case VendorChartError():
return chartError(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( VendorBrandInitLoading value)?  brandInitLoading,TResult? Function( VendorBrandInitSuccess value)?  brandInitSuccess,TResult? Function( VendorBrandInitError value)?  brandInitError,TResult? Function( VendorStatsLoading value)?  statsLoading,TResult? Function( VendorStatsSuccess value)?  statsSuccess,TResult? Function( VendorStatsError value)?  statsError,TResult? Function( VendorChartLoading value)?  chartLoading,TResult? Function( VendorChartSuccess value)?  chartSuccess,TResult? Function( VendorChartError value)?  chartError,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case VendorBrandInitLoading() when brandInitLoading != null:
return brandInitLoading(_that);case VendorBrandInitSuccess() when brandInitSuccess != null:
return brandInitSuccess(_that);case VendorBrandInitError() when brandInitError != null:
return brandInitError(_that);case VendorStatsLoading() when statsLoading != null:
return statsLoading(_that);case VendorStatsSuccess() when statsSuccess != null:
return statsSuccess(_that);case VendorStatsError() when statsError != null:
return statsError(_that);case VendorChartLoading() when chartLoading != null:
return chartLoading(_that);case VendorChartSuccess() when chartSuccess != null:
return chartSuccess(_that);case VendorChartError() when chartError != null:
return chartError(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  brandInitLoading,TResult Function()?  brandInitSuccess,TResult Function( String message)?  brandInitError,TResult Function()?  statsLoading,TResult Function( VendorStatsData stats)?  statsSuccess,TResult Function( String message)?  statsError,TResult Function()?  chartLoading,TResult Function( SalesChartData chart)?  chartSuccess,TResult Function( String message)?  chartError,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case VendorBrandInitLoading() when brandInitLoading != null:
return brandInitLoading();case VendorBrandInitSuccess() when brandInitSuccess != null:
return brandInitSuccess();case VendorBrandInitError() when brandInitError != null:
return brandInitError(_that.message);case VendorStatsLoading() when statsLoading != null:
return statsLoading();case VendorStatsSuccess() when statsSuccess != null:
return statsSuccess(_that.stats);case VendorStatsError() when statsError != null:
return statsError(_that.message);case VendorChartLoading() when chartLoading != null:
return chartLoading();case VendorChartSuccess() when chartSuccess != null:
return chartSuccess(_that.chart);case VendorChartError() when chartError != null:
return chartError(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  brandInitLoading,required TResult Function()  brandInitSuccess,required TResult Function( String message)  brandInitError,required TResult Function()  statsLoading,required TResult Function( VendorStatsData stats)  statsSuccess,required TResult Function( String message)  statsError,required TResult Function()  chartLoading,required TResult Function( SalesChartData chart)  chartSuccess,required TResult Function( String message)  chartError,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case VendorBrandInitLoading():
return brandInitLoading();case VendorBrandInitSuccess():
return brandInitSuccess();case VendorBrandInitError():
return brandInitError(_that.message);case VendorStatsLoading():
return statsLoading();case VendorStatsSuccess():
return statsSuccess(_that.stats);case VendorStatsError():
return statsError(_that.message);case VendorChartLoading():
return chartLoading();case VendorChartSuccess():
return chartSuccess(_that.chart);case VendorChartError():
return chartError(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  brandInitLoading,TResult? Function()?  brandInitSuccess,TResult? Function( String message)?  brandInitError,TResult? Function()?  statsLoading,TResult? Function( VendorStatsData stats)?  statsSuccess,TResult? Function( String message)?  statsError,TResult? Function()?  chartLoading,TResult? Function( SalesChartData chart)?  chartSuccess,TResult? Function( String message)?  chartError,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case VendorBrandInitLoading() when brandInitLoading != null:
return brandInitLoading();case VendorBrandInitSuccess() when brandInitSuccess != null:
return brandInitSuccess();case VendorBrandInitError() when brandInitError != null:
return brandInitError(_that.message);case VendorStatsLoading() when statsLoading != null:
return statsLoading();case VendorStatsSuccess() when statsSuccess != null:
return statsSuccess(_that.stats);case VendorStatsError() when statsError != null:
return statsError(_that.message);case VendorChartLoading() when chartLoading != null:
return chartLoading();case VendorChartSuccess() when chartSuccess != null:
return chartSuccess(_that.chart);case VendorChartError() when chartError != null:
return chartError(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements VendorDashboardState {
  const _Initial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'VendorDashboardState.initial()';
}


}




/// @nodoc


class VendorBrandInitLoading implements VendorDashboardState {
  const VendorBrandInitLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorBrandInitLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'VendorDashboardState.brandInitLoading()';
}


}




/// @nodoc


class VendorBrandInitSuccess implements VendorDashboardState {
  const VendorBrandInitSuccess();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorBrandInitSuccess);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'VendorDashboardState.brandInitSuccess()';
}


}




/// @nodoc


class VendorBrandInitError implements VendorDashboardState {
  const VendorBrandInitError({required this.message});
  

 final  String message;

/// Create a copy of VendorDashboardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VendorBrandInitErrorCopyWith<VendorBrandInitError> get copyWith => _$VendorBrandInitErrorCopyWithImpl<VendorBrandInitError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorBrandInitError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'VendorDashboardState.brandInitError(message: $message)';
}


}

/// @nodoc
abstract mixin class $VendorBrandInitErrorCopyWith<$Res> implements $VendorDashboardStateCopyWith<$Res> {
  factory $VendorBrandInitErrorCopyWith(VendorBrandInitError value, $Res Function(VendorBrandInitError) _then) = _$VendorBrandInitErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$VendorBrandInitErrorCopyWithImpl<$Res>
    implements $VendorBrandInitErrorCopyWith<$Res> {
  _$VendorBrandInitErrorCopyWithImpl(this._self, this._then);

  final VendorBrandInitError _self;
  final $Res Function(VendorBrandInitError) _then;

/// Create a copy of VendorDashboardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(VendorBrandInitError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class VendorStatsLoading implements VendorDashboardState {
  const VendorStatsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorStatsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'VendorDashboardState.statsLoading()';
}


}




/// @nodoc


class VendorStatsSuccess implements VendorDashboardState {
  const VendorStatsSuccess(this.stats);
  

 final  VendorStatsData stats;

/// Create a copy of VendorDashboardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VendorStatsSuccessCopyWith<VendorStatsSuccess> get copyWith => _$VendorStatsSuccessCopyWithImpl<VendorStatsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorStatsSuccess&&(identical(other.stats, stats) || other.stats == stats));
}


@override
int get hashCode => Object.hash(runtimeType,stats);

@override
String toString() {
  return 'VendorDashboardState.statsSuccess(stats: $stats)';
}


}

/// @nodoc
abstract mixin class $VendorStatsSuccessCopyWith<$Res> implements $VendorDashboardStateCopyWith<$Res> {
  factory $VendorStatsSuccessCopyWith(VendorStatsSuccess value, $Res Function(VendorStatsSuccess) _then) = _$VendorStatsSuccessCopyWithImpl;
@useResult
$Res call({
 VendorStatsData stats
});




}
/// @nodoc
class _$VendorStatsSuccessCopyWithImpl<$Res>
    implements $VendorStatsSuccessCopyWith<$Res> {
  _$VendorStatsSuccessCopyWithImpl(this._self, this._then);

  final VendorStatsSuccess _self;
  final $Res Function(VendorStatsSuccess) _then;

/// Create a copy of VendorDashboardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? stats = null,}) {
  return _then(VendorStatsSuccess(
null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as VendorStatsData,
  ));
}


}

/// @nodoc


class VendorStatsError implements VendorDashboardState {
  const VendorStatsError({required this.message});
  

 final  String message;

/// Create a copy of VendorDashboardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VendorStatsErrorCopyWith<VendorStatsError> get copyWith => _$VendorStatsErrorCopyWithImpl<VendorStatsError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorStatsError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'VendorDashboardState.statsError(message: $message)';
}


}

/// @nodoc
abstract mixin class $VendorStatsErrorCopyWith<$Res> implements $VendorDashboardStateCopyWith<$Res> {
  factory $VendorStatsErrorCopyWith(VendorStatsError value, $Res Function(VendorStatsError) _then) = _$VendorStatsErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$VendorStatsErrorCopyWithImpl<$Res>
    implements $VendorStatsErrorCopyWith<$Res> {
  _$VendorStatsErrorCopyWithImpl(this._self, this._then);

  final VendorStatsError _self;
  final $Res Function(VendorStatsError) _then;

/// Create a copy of VendorDashboardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(VendorStatsError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class VendorChartLoading implements VendorDashboardState {
  const VendorChartLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorChartLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'VendorDashboardState.chartLoading()';
}


}




/// @nodoc


class VendorChartSuccess implements VendorDashboardState {
  const VendorChartSuccess(this.chart);
  

 final  SalesChartData chart;

/// Create a copy of VendorDashboardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VendorChartSuccessCopyWith<VendorChartSuccess> get copyWith => _$VendorChartSuccessCopyWithImpl<VendorChartSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorChartSuccess&&(identical(other.chart, chart) || other.chart == chart));
}


@override
int get hashCode => Object.hash(runtimeType,chart);

@override
String toString() {
  return 'VendorDashboardState.chartSuccess(chart: $chart)';
}


}

/// @nodoc
abstract mixin class $VendorChartSuccessCopyWith<$Res> implements $VendorDashboardStateCopyWith<$Res> {
  factory $VendorChartSuccessCopyWith(VendorChartSuccess value, $Res Function(VendorChartSuccess) _then) = _$VendorChartSuccessCopyWithImpl;
@useResult
$Res call({
 SalesChartData chart
});




}
/// @nodoc
class _$VendorChartSuccessCopyWithImpl<$Res>
    implements $VendorChartSuccessCopyWith<$Res> {
  _$VendorChartSuccessCopyWithImpl(this._self, this._then);

  final VendorChartSuccess _self;
  final $Res Function(VendorChartSuccess) _then;

/// Create a copy of VendorDashboardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? chart = null,}) {
  return _then(VendorChartSuccess(
null == chart ? _self.chart : chart // ignore: cast_nullable_to_non_nullable
as SalesChartData,
  ));
}


}

/// @nodoc


class VendorChartError implements VendorDashboardState {
  const VendorChartError({required this.message});
  

 final  String message;

/// Create a copy of VendorDashboardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VendorChartErrorCopyWith<VendorChartError> get copyWith => _$VendorChartErrorCopyWithImpl<VendorChartError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VendorChartError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'VendorDashboardState.chartError(message: $message)';
}


}

/// @nodoc
abstract mixin class $VendorChartErrorCopyWith<$Res> implements $VendorDashboardStateCopyWith<$Res> {
  factory $VendorChartErrorCopyWith(VendorChartError value, $Res Function(VendorChartError) _then) = _$VendorChartErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$VendorChartErrorCopyWithImpl<$Res>
    implements $VendorChartErrorCopyWith<$Res> {
  _$VendorChartErrorCopyWithImpl(this._self, this._then);

  final VendorChartError _self;
  final $Res Function(VendorChartError) _then;

/// Create a copy of VendorDashboardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(VendorChartError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
