// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'push_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PushState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PushState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PushState()';
}


}

/// @nodoc
class $PushStateCopyWith<$Res>  {
$PushStateCopyWith(PushState _, $Res Function(PushState) __);
}


/// Adds pattern-matching-related methods to [PushState].
extension PushStatePatterns on PushState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PushIdle value)?  idle,TResult Function( PushSending value)?  sending,TResult Function( PushSent value)?  sent,TResult Function( PushError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PushIdle() when idle != null:
return idle(_that);case PushSending() when sending != null:
return sending(_that);case PushSent() when sent != null:
return sent(_that);case PushError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PushIdle value)  idle,required TResult Function( PushSending value)  sending,required TResult Function( PushSent value)  sent,required TResult Function( PushError value)  error,}){
final _that = this;
switch (_that) {
case PushIdle():
return idle(_that);case PushSending():
return sending(_that);case PushSent():
return sent(_that);case PushError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PushIdle value)?  idle,TResult? Function( PushSending value)?  sending,TResult? Function( PushSent value)?  sent,TResult? Function( PushError value)?  error,}){
final _that = this;
switch (_that) {
case PushIdle() when idle != null:
return idle(_that);case PushSending() when sending != null:
return sending(_that);case PushSent() when sent != null:
return sent(_that);case PushError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  sending,TResult Function()?  sent,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PushIdle() when idle != null:
return idle();case PushSending() when sending != null:
return sending();case PushSent() when sent != null:
return sent();case PushError() when error != null:
return error(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  sending,required TResult Function()  sent,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case PushIdle():
return idle();case PushSending():
return sending();case PushSent():
return sent();case PushError():
return error(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  sending,TResult? Function()?  sent,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case PushIdle() when idle != null:
return idle();case PushSending() when sending != null:
return sending();case PushSent() when sent != null:
return sent();case PushError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class PushIdle implements PushState {
  const PushIdle();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PushIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PushState.idle()';
}


}




/// @nodoc


class PushSending implements PushState {
  const PushSending();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PushSending);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PushState.sending()';
}


}




/// @nodoc


class PushSent implements PushState {
  const PushSent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PushSent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PushState.sent()';
}


}




/// @nodoc


class PushError implements PushState {
  const PushError({required this.message});
  

 final  String message;

/// Create a copy of PushState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PushErrorCopyWith<PushError> get copyWith => _$PushErrorCopyWithImpl<PushError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PushError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'PushState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $PushErrorCopyWith<$Res> implements $PushStateCopyWith<$Res> {
  factory $PushErrorCopyWith(PushError value, $Res Function(PushError) _then) = _$PushErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$PushErrorCopyWithImpl<$Res>
    implements $PushErrorCopyWith<$Res> {
  _$PushErrorCopyWithImpl(this._self, this._then);

  final PushError _self;
  final $Res Function(PushError) _then;

/// Create a copy of PushState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(PushError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
