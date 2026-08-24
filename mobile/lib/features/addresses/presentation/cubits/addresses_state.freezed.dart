// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'addresses_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AddressesState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressesState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AddressesState()';
}


}

/// @nodoc
class $AddressesStateCopyWith<$Res>  {
$AddressesStateCopyWith(AddressesState _, $Res Function(AddressesState) __);
}


/// Adds pattern-matching-related methods to [AddressesState].
extension AddressesStatePatterns on AddressesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AddressesInitial value)?  initial,TResult Function( AddressesLoading value)?  loading,TResult Function( AddressesLoaded value)?  loaded,TResult Function( AddressesLoadError value)?  loadError,TResult Function( AddressMutating value)?  mutating,TResult Function( AddressMutationSucceeded value)?  mutationSucceeded,TResult Function( AddressMutationFailed value)?  mutationFailed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AddressesInitial() when initial != null:
return initial(_that);case AddressesLoading() when loading != null:
return loading(_that);case AddressesLoaded() when loaded != null:
return loaded(_that);case AddressesLoadError() when loadError != null:
return loadError(_that);case AddressMutating() when mutating != null:
return mutating(_that);case AddressMutationSucceeded() when mutationSucceeded != null:
return mutationSucceeded(_that);case AddressMutationFailed() when mutationFailed != null:
return mutationFailed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AddressesInitial value)  initial,required TResult Function( AddressesLoading value)  loading,required TResult Function( AddressesLoaded value)  loaded,required TResult Function( AddressesLoadError value)  loadError,required TResult Function( AddressMutating value)  mutating,required TResult Function( AddressMutationSucceeded value)  mutationSucceeded,required TResult Function( AddressMutationFailed value)  mutationFailed,}){
final _that = this;
switch (_that) {
case AddressesInitial():
return initial(_that);case AddressesLoading():
return loading(_that);case AddressesLoaded():
return loaded(_that);case AddressesLoadError():
return loadError(_that);case AddressMutating():
return mutating(_that);case AddressMutationSucceeded():
return mutationSucceeded(_that);case AddressMutationFailed():
return mutationFailed(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AddressesInitial value)?  initial,TResult? Function( AddressesLoading value)?  loading,TResult? Function( AddressesLoaded value)?  loaded,TResult? Function( AddressesLoadError value)?  loadError,TResult? Function( AddressMutating value)?  mutating,TResult? Function( AddressMutationSucceeded value)?  mutationSucceeded,TResult? Function( AddressMutationFailed value)?  mutationFailed,}){
final _that = this;
switch (_that) {
case AddressesInitial() when initial != null:
return initial(_that);case AddressesLoading() when loading != null:
return loading(_that);case AddressesLoaded() when loaded != null:
return loaded(_that);case AddressesLoadError() when loadError != null:
return loadError(_that);case AddressMutating() when mutating != null:
return mutating(_that);case AddressMutationSucceeded() when mutationSucceeded != null:
return mutationSucceeded(_that);case AddressMutationFailed() when mutationFailed != null:
return mutationFailed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<AddressModel> addresses)?  loaded,TResult Function( String message)?  loadError,TResult Function( AddressMutationType type)?  mutating,TResult Function( AddressMutationType type)?  mutationSucceeded,TResult Function( String message)?  mutationFailed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AddressesInitial() when initial != null:
return initial();case AddressesLoading() when loading != null:
return loading();case AddressesLoaded() when loaded != null:
return loaded(_that.addresses);case AddressesLoadError() when loadError != null:
return loadError(_that.message);case AddressMutating() when mutating != null:
return mutating(_that.type);case AddressMutationSucceeded() when mutationSucceeded != null:
return mutationSucceeded(_that.type);case AddressMutationFailed() when mutationFailed != null:
return mutationFailed(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<AddressModel> addresses)  loaded,required TResult Function( String message)  loadError,required TResult Function( AddressMutationType type)  mutating,required TResult Function( AddressMutationType type)  mutationSucceeded,required TResult Function( String message)  mutationFailed,}) {final _that = this;
switch (_that) {
case AddressesInitial():
return initial();case AddressesLoading():
return loading();case AddressesLoaded():
return loaded(_that.addresses);case AddressesLoadError():
return loadError(_that.message);case AddressMutating():
return mutating(_that.type);case AddressMutationSucceeded():
return mutationSucceeded(_that.type);case AddressMutationFailed():
return mutationFailed(_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<AddressModel> addresses)?  loaded,TResult? Function( String message)?  loadError,TResult? Function( AddressMutationType type)?  mutating,TResult? Function( AddressMutationType type)?  mutationSucceeded,TResult? Function( String message)?  mutationFailed,}) {final _that = this;
switch (_that) {
case AddressesInitial() when initial != null:
return initial();case AddressesLoading() when loading != null:
return loading();case AddressesLoaded() when loaded != null:
return loaded(_that.addresses);case AddressesLoadError() when loadError != null:
return loadError(_that.message);case AddressMutating() when mutating != null:
return mutating(_that.type);case AddressMutationSucceeded() when mutationSucceeded != null:
return mutationSucceeded(_that.type);case AddressMutationFailed() when mutationFailed != null:
return mutationFailed(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class AddressesInitial implements AddressesState {
  const AddressesInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressesInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AddressesState.initial()';
}


}




/// @nodoc


class AddressesLoading implements AddressesState {
  const AddressesLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressesLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AddressesState.loading()';
}


}




/// @nodoc


class AddressesLoaded implements AddressesState {
  const AddressesLoaded(final  List<AddressModel> addresses): _addresses = addresses;
  

 final  List<AddressModel> _addresses;
 List<AddressModel> get addresses {
  if (_addresses is EqualUnmodifiableListView) return _addresses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_addresses);
}


/// Create a copy of AddressesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddressesLoadedCopyWith<AddressesLoaded> get copyWith => _$AddressesLoadedCopyWithImpl<AddressesLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressesLoaded&&const DeepCollectionEquality().equals(other._addresses, _addresses));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_addresses));

@override
String toString() {
  return 'AddressesState.loaded(addresses: $addresses)';
}


}

/// @nodoc
abstract mixin class $AddressesLoadedCopyWith<$Res> implements $AddressesStateCopyWith<$Res> {
  factory $AddressesLoadedCopyWith(AddressesLoaded value, $Res Function(AddressesLoaded) _then) = _$AddressesLoadedCopyWithImpl;
@useResult
$Res call({
 List<AddressModel> addresses
});




}
/// @nodoc
class _$AddressesLoadedCopyWithImpl<$Res>
    implements $AddressesLoadedCopyWith<$Res> {
  _$AddressesLoadedCopyWithImpl(this._self, this._then);

  final AddressesLoaded _self;
  final $Res Function(AddressesLoaded) _then;

/// Create a copy of AddressesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? addresses = null,}) {
  return _then(AddressesLoaded(
null == addresses ? _self._addresses : addresses // ignore: cast_nullable_to_non_nullable
as List<AddressModel>,
  ));
}


}

/// @nodoc


class AddressesLoadError implements AddressesState {
  const AddressesLoadError(this.message);
  

 final  String message;

/// Create a copy of AddressesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddressesLoadErrorCopyWith<AddressesLoadError> get copyWith => _$AddressesLoadErrorCopyWithImpl<AddressesLoadError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressesLoadError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'AddressesState.loadError(message: $message)';
}


}

/// @nodoc
abstract mixin class $AddressesLoadErrorCopyWith<$Res> implements $AddressesStateCopyWith<$Res> {
  factory $AddressesLoadErrorCopyWith(AddressesLoadError value, $Res Function(AddressesLoadError) _then) = _$AddressesLoadErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$AddressesLoadErrorCopyWithImpl<$Res>
    implements $AddressesLoadErrorCopyWith<$Res> {
  _$AddressesLoadErrorCopyWithImpl(this._self, this._then);

  final AddressesLoadError _self;
  final $Res Function(AddressesLoadError) _then;

/// Create a copy of AddressesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(AddressesLoadError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AddressMutating implements AddressesState {
  const AddressMutating(this.type);
  

 final  AddressMutationType type;

/// Create a copy of AddressesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddressMutatingCopyWith<AddressMutating> get copyWith => _$AddressMutatingCopyWithImpl<AddressMutating>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressMutating&&(identical(other.type, type) || other.type == type));
}


@override
int get hashCode => Object.hash(runtimeType,type);

@override
String toString() {
  return 'AddressesState.mutating(type: $type)';
}


}

/// @nodoc
abstract mixin class $AddressMutatingCopyWith<$Res> implements $AddressesStateCopyWith<$Res> {
  factory $AddressMutatingCopyWith(AddressMutating value, $Res Function(AddressMutating) _then) = _$AddressMutatingCopyWithImpl;
@useResult
$Res call({
 AddressMutationType type
});




}
/// @nodoc
class _$AddressMutatingCopyWithImpl<$Res>
    implements $AddressMutatingCopyWith<$Res> {
  _$AddressMutatingCopyWithImpl(this._self, this._then);

  final AddressMutating _self;
  final $Res Function(AddressMutating) _then;

/// Create a copy of AddressesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? type = null,}) {
  return _then(AddressMutating(
null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AddressMutationType,
  ));
}


}

/// @nodoc


class AddressMutationSucceeded implements AddressesState {
  const AddressMutationSucceeded(this.type);
  

 final  AddressMutationType type;

/// Create a copy of AddressesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddressMutationSucceededCopyWith<AddressMutationSucceeded> get copyWith => _$AddressMutationSucceededCopyWithImpl<AddressMutationSucceeded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressMutationSucceeded&&(identical(other.type, type) || other.type == type));
}


@override
int get hashCode => Object.hash(runtimeType,type);

@override
String toString() {
  return 'AddressesState.mutationSucceeded(type: $type)';
}


}

/// @nodoc
abstract mixin class $AddressMutationSucceededCopyWith<$Res> implements $AddressesStateCopyWith<$Res> {
  factory $AddressMutationSucceededCopyWith(AddressMutationSucceeded value, $Res Function(AddressMutationSucceeded) _then) = _$AddressMutationSucceededCopyWithImpl;
@useResult
$Res call({
 AddressMutationType type
});




}
/// @nodoc
class _$AddressMutationSucceededCopyWithImpl<$Res>
    implements $AddressMutationSucceededCopyWith<$Res> {
  _$AddressMutationSucceededCopyWithImpl(this._self, this._then);

  final AddressMutationSucceeded _self;
  final $Res Function(AddressMutationSucceeded) _then;

/// Create a copy of AddressesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? type = null,}) {
  return _then(AddressMutationSucceeded(
null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AddressMutationType,
  ));
}


}

/// @nodoc


class AddressMutationFailed implements AddressesState {
  const AddressMutationFailed(this.message);
  

 final  String message;

/// Create a copy of AddressesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddressMutationFailedCopyWith<AddressMutationFailed> get copyWith => _$AddressMutationFailedCopyWithImpl<AddressMutationFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressMutationFailed&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'AddressesState.mutationFailed(message: $message)';
}


}

/// @nodoc
abstract mixin class $AddressMutationFailedCopyWith<$Res> implements $AddressesStateCopyWith<$Res> {
  factory $AddressMutationFailedCopyWith(AddressMutationFailed value, $Res Function(AddressMutationFailed) _then) = _$AddressMutationFailedCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$AddressMutationFailedCopyWithImpl<$Res>
    implements $AddressMutationFailedCopyWith<$Res> {
  _$AddressMutationFailedCopyWithImpl(this._self, this._then);

  final AddressMutationFailed _self;
  final $Res Function(AddressMutationFailed) _then;

/// Create a copy of AddressesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(AddressMutationFailed(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
