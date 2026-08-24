// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settlements_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SettlementsState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettlementsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SettlementsState()';
}


}

/// @nodoc
class $SettlementsStateCopyWith<$Res>  {
$SettlementsStateCopyWith(SettlementsState _, $Res Function(SettlementsState) __);
}


/// Adds pattern-matching-related methods to [SettlementsState].
extension SettlementsStatePatterns on SettlementsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SettlementsInitial value)?  initial,TResult Function( SettlementsLoading value)?  loading,TResult Function( SettlementsReady value)?  ready,TResult Function( SettlementsError value)?  error,TResult Function( SettlementsActionError value)?  actionError,TResult Function( SettlementsActionSuccess value)?  actionSuccess,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SettlementsInitial() when initial != null:
return initial(_that);case SettlementsLoading() when loading != null:
return loading(_that);case SettlementsReady() when ready != null:
return ready(_that);case SettlementsError() when error != null:
return error(_that);case SettlementsActionError() when actionError != null:
return actionError(_that);case SettlementsActionSuccess() when actionSuccess != null:
return actionSuccess(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SettlementsInitial value)  initial,required TResult Function( SettlementsLoading value)  loading,required TResult Function( SettlementsReady value)  ready,required TResult Function( SettlementsError value)  error,required TResult Function( SettlementsActionError value)  actionError,required TResult Function( SettlementsActionSuccess value)  actionSuccess,}){
final _that = this;
switch (_that) {
case SettlementsInitial():
return initial(_that);case SettlementsLoading():
return loading(_that);case SettlementsReady():
return ready(_that);case SettlementsError():
return error(_that);case SettlementsActionError():
return actionError(_that);case SettlementsActionSuccess():
return actionSuccess(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SettlementsInitial value)?  initial,TResult? Function( SettlementsLoading value)?  loading,TResult? Function( SettlementsReady value)?  ready,TResult? Function( SettlementsError value)?  error,TResult? Function( SettlementsActionError value)?  actionError,TResult? Function( SettlementsActionSuccess value)?  actionSuccess,}){
final _that = this;
switch (_that) {
case SettlementsInitial() when initial != null:
return initial(_that);case SettlementsLoading() when loading != null:
return loading(_that);case SettlementsReady() when ready != null:
return ready(_that);case SettlementsError() when error != null:
return error(_that);case SettlementsActionError() when actionError != null:
return actionError(_that);case SettlementsActionSuccess() when actionSuccess != null:
return actionSuccess(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( SettlementsDataModel data,  SettlementRowModel? selected,  bool actionLoading)?  ready,TResult Function( String message)?  error,TResult Function( String message)?  actionError,TResult Function( String message)?  actionSuccess,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SettlementsInitial() when initial != null:
return initial();case SettlementsLoading() when loading != null:
return loading();case SettlementsReady() when ready != null:
return ready(_that.data,_that.selected,_that.actionLoading);case SettlementsError() when error != null:
return error(_that.message);case SettlementsActionError() when actionError != null:
return actionError(_that.message);case SettlementsActionSuccess() when actionSuccess != null:
return actionSuccess(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( SettlementsDataModel data,  SettlementRowModel? selected,  bool actionLoading)  ready,required TResult Function( String message)  error,required TResult Function( String message)  actionError,required TResult Function( String message)  actionSuccess,}) {final _that = this;
switch (_that) {
case SettlementsInitial():
return initial();case SettlementsLoading():
return loading();case SettlementsReady():
return ready(_that.data,_that.selected,_that.actionLoading);case SettlementsError():
return error(_that.message);case SettlementsActionError():
return actionError(_that.message);case SettlementsActionSuccess():
return actionSuccess(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( SettlementsDataModel data,  SettlementRowModel? selected,  bool actionLoading)?  ready,TResult? Function( String message)?  error,TResult? Function( String message)?  actionError,TResult? Function( String message)?  actionSuccess,}) {final _that = this;
switch (_that) {
case SettlementsInitial() when initial != null:
return initial();case SettlementsLoading() when loading != null:
return loading();case SettlementsReady() when ready != null:
return ready(_that.data,_that.selected,_that.actionLoading);case SettlementsError() when error != null:
return error(_that.message);case SettlementsActionError() when actionError != null:
return actionError(_that.message);case SettlementsActionSuccess() when actionSuccess != null:
return actionSuccess(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class SettlementsInitial implements SettlementsState {
  const SettlementsInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettlementsInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SettlementsState.initial()';
}


}




/// @nodoc


class SettlementsLoading implements SettlementsState {
  const SettlementsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettlementsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SettlementsState.loading()';
}


}




/// @nodoc


class SettlementsReady implements SettlementsState {
  const SettlementsReady({required this.data, this.selected, this.actionLoading = false});
  

 final  SettlementsDataModel data;
 final  SettlementRowModel? selected;
@JsonKey() final  bool actionLoading;

/// Create a copy of SettlementsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettlementsReadyCopyWith<SettlementsReady> get copyWith => _$SettlementsReadyCopyWithImpl<SettlementsReady>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettlementsReady&&(identical(other.data, data) || other.data == data)&&(identical(other.selected, selected) || other.selected == selected)&&(identical(other.actionLoading, actionLoading) || other.actionLoading == actionLoading));
}


@override
int get hashCode => Object.hash(runtimeType,data,selected,actionLoading);

@override
String toString() {
  return 'SettlementsState.ready(data: $data, selected: $selected, actionLoading: $actionLoading)';
}


}

/// @nodoc
abstract mixin class $SettlementsReadyCopyWith<$Res> implements $SettlementsStateCopyWith<$Res> {
  factory $SettlementsReadyCopyWith(SettlementsReady value, $Res Function(SettlementsReady) _then) = _$SettlementsReadyCopyWithImpl;
@useResult
$Res call({
 SettlementsDataModel data, SettlementRowModel? selected, bool actionLoading
});




}
/// @nodoc
class _$SettlementsReadyCopyWithImpl<$Res>
    implements $SettlementsReadyCopyWith<$Res> {
  _$SettlementsReadyCopyWithImpl(this._self, this._then);

  final SettlementsReady _self;
  final $Res Function(SettlementsReady) _then;

/// Create a copy of SettlementsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,Object? selected = freezed,Object? actionLoading = null,}) {
  return _then(SettlementsReady(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as SettlementsDataModel,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as SettlementRowModel?,actionLoading: null == actionLoading ? _self.actionLoading : actionLoading // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class SettlementsError implements SettlementsState {
  const SettlementsError({required this.message});
  

 final  String message;

/// Create a copy of SettlementsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettlementsErrorCopyWith<SettlementsError> get copyWith => _$SettlementsErrorCopyWithImpl<SettlementsError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettlementsError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'SettlementsState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $SettlementsErrorCopyWith<$Res> implements $SettlementsStateCopyWith<$Res> {
  factory $SettlementsErrorCopyWith(SettlementsError value, $Res Function(SettlementsError) _then) = _$SettlementsErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$SettlementsErrorCopyWithImpl<$Res>
    implements $SettlementsErrorCopyWith<$Res> {
  _$SettlementsErrorCopyWithImpl(this._self, this._then);

  final SettlementsError _self;
  final $Res Function(SettlementsError) _then;

/// Create a copy of SettlementsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(SettlementsError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SettlementsActionError implements SettlementsState {
  const SettlementsActionError({required this.message});
  

 final  String message;

/// Create a copy of SettlementsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettlementsActionErrorCopyWith<SettlementsActionError> get copyWith => _$SettlementsActionErrorCopyWithImpl<SettlementsActionError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettlementsActionError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'SettlementsState.actionError(message: $message)';
}


}

/// @nodoc
abstract mixin class $SettlementsActionErrorCopyWith<$Res> implements $SettlementsStateCopyWith<$Res> {
  factory $SettlementsActionErrorCopyWith(SettlementsActionError value, $Res Function(SettlementsActionError) _then) = _$SettlementsActionErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$SettlementsActionErrorCopyWithImpl<$Res>
    implements $SettlementsActionErrorCopyWith<$Res> {
  _$SettlementsActionErrorCopyWithImpl(this._self, this._then);

  final SettlementsActionError _self;
  final $Res Function(SettlementsActionError) _then;

/// Create a copy of SettlementsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(SettlementsActionError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SettlementsActionSuccess implements SettlementsState {
  const SettlementsActionSuccess({required this.message});
  

 final  String message;

/// Create a copy of SettlementsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettlementsActionSuccessCopyWith<SettlementsActionSuccess> get copyWith => _$SettlementsActionSuccessCopyWithImpl<SettlementsActionSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettlementsActionSuccess&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'SettlementsState.actionSuccess(message: $message)';
}


}

/// @nodoc
abstract mixin class $SettlementsActionSuccessCopyWith<$Res> implements $SettlementsStateCopyWith<$Res> {
  factory $SettlementsActionSuccessCopyWith(SettlementsActionSuccess value, $Res Function(SettlementsActionSuccess) _then) = _$SettlementsActionSuccessCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$SettlementsActionSuccessCopyWithImpl<$Res>
    implements $SettlementsActionSuccessCopyWith<$Res> {
  _$SettlementsActionSuccessCopyWithImpl(this._self, this._then);

  final SettlementsActionSuccess _self;
  final $Res Function(SettlementsActionSuccess) _then;

/// Create a copy of SettlementsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(SettlementsActionSuccess(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
