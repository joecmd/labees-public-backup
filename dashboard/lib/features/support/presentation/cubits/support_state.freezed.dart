// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'support_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SupportState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupportState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SupportState()';
}


}

/// @nodoc
class $SupportStateCopyWith<$Res>  {
$SupportStateCopyWith(SupportState _, $Res Function(SupportState) __);
}


/// Adds pattern-matching-related methods to [SupportState].
extension SupportStatePatterns on SupportState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SupportInitial value)?  initial,TResult Function( SupportLoading value)?  loading,TResult Function( SupportReady value)?  ready,TResult Function( SupportError value)?  error,TResult Function( SupportActionError value)?  actionError,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SupportInitial() when initial != null:
return initial(_that);case SupportLoading() when loading != null:
return loading(_that);case SupportReady() when ready != null:
return ready(_that);case SupportError() when error != null:
return error(_that);case SupportActionError() when actionError != null:
return actionError(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SupportInitial value)  initial,required TResult Function( SupportLoading value)  loading,required TResult Function( SupportReady value)  ready,required TResult Function( SupportError value)  error,required TResult Function( SupportActionError value)  actionError,}){
final _that = this;
switch (_that) {
case SupportInitial():
return initial(_that);case SupportLoading():
return loading(_that);case SupportReady():
return ready(_that);case SupportError():
return error(_that);case SupportActionError():
return actionError(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SupportInitial value)?  initial,TResult? Function( SupportLoading value)?  loading,TResult? Function( SupportReady value)?  ready,TResult? Function( SupportError value)?  error,TResult? Function( SupportActionError value)?  actionError,}){
final _that = this;
switch (_that) {
case SupportInitial() when initial != null:
return initial(_that);case SupportLoading() when loading != null:
return loading(_that);case SupportReady() when ready != null:
return ready(_that);case SupportError() when error != null:
return error(_that);case SupportActionError() when actionError != null:
return actionError(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<SupportTicketModel> tickets,  SupportTicketModel? selected,  List<AdminUserModel> agents,  bool actionLoading)?  ready,TResult Function( String message)?  error,TResult Function( String message)?  actionError,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SupportInitial() when initial != null:
return initial();case SupportLoading() when loading != null:
return loading();case SupportReady() when ready != null:
return ready(_that.tickets,_that.selected,_that.agents,_that.actionLoading);case SupportError() when error != null:
return error(_that.message);case SupportActionError() when actionError != null:
return actionError(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<SupportTicketModel> tickets,  SupportTicketModel? selected,  List<AdminUserModel> agents,  bool actionLoading)  ready,required TResult Function( String message)  error,required TResult Function( String message)  actionError,}) {final _that = this;
switch (_that) {
case SupportInitial():
return initial();case SupportLoading():
return loading();case SupportReady():
return ready(_that.tickets,_that.selected,_that.agents,_that.actionLoading);case SupportError():
return error(_that.message);case SupportActionError():
return actionError(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<SupportTicketModel> tickets,  SupportTicketModel? selected,  List<AdminUserModel> agents,  bool actionLoading)?  ready,TResult? Function( String message)?  error,TResult? Function( String message)?  actionError,}) {final _that = this;
switch (_that) {
case SupportInitial() when initial != null:
return initial();case SupportLoading() when loading != null:
return loading();case SupportReady() when ready != null:
return ready(_that.tickets,_that.selected,_that.agents,_that.actionLoading);case SupportError() when error != null:
return error(_that.message);case SupportActionError() when actionError != null:
return actionError(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class SupportInitial implements SupportState {
  const SupportInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupportInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SupportState.initial()';
}


}




/// @nodoc


class SupportLoading implements SupportState {
  const SupportLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupportLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SupportState.loading()';
}


}




/// @nodoc


class SupportReady implements SupportState {
  const SupportReady({required final  List<SupportTicketModel> tickets, this.selected, final  List<AdminUserModel> agents = const [], this.actionLoading = false}): _tickets = tickets,_agents = agents;
  

 final  List<SupportTicketModel> _tickets;
 List<SupportTicketModel> get tickets {
  if (_tickets is EqualUnmodifiableListView) return _tickets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tickets);
}

 final  SupportTicketModel? selected;
 final  List<AdminUserModel> _agents;
@JsonKey() List<AdminUserModel> get agents {
  if (_agents is EqualUnmodifiableListView) return _agents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_agents);
}

@JsonKey() final  bool actionLoading;

/// Create a copy of SupportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupportReadyCopyWith<SupportReady> get copyWith => _$SupportReadyCopyWithImpl<SupportReady>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupportReady&&const DeepCollectionEquality().equals(other._tickets, _tickets)&&(identical(other.selected, selected) || other.selected == selected)&&const DeepCollectionEquality().equals(other._agents, _agents)&&(identical(other.actionLoading, actionLoading) || other.actionLoading == actionLoading));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_tickets),selected,const DeepCollectionEquality().hash(_agents),actionLoading);

@override
String toString() {
  return 'SupportState.ready(tickets: $tickets, selected: $selected, agents: $agents, actionLoading: $actionLoading)';
}


}

/// @nodoc
abstract mixin class $SupportReadyCopyWith<$Res> implements $SupportStateCopyWith<$Res> {
  factory $SupportReadyCopyWith(SupportReady value, $Res Function(SupportReady) _then) = _$SupportReadyCopyWithImpl;
@useResult
$Res call({
 List<SupportTicketModel> tickets, SupportTicketModel? selected, List<AdminUserModel> agents, bool actionLoading
});




}
/// @nodoc
class _$SupportReadyCopyWithImpl<$Res>
    implements $SupportReadyCopyWith<$Res> {
  _$SupportReadyCopyWithImpl(this._self, this._then);

  final SupportReady _self;
  final $Res Function(SupportReady) _then;

/// Create a copy of SupportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? tickets = null,Object? selected = freezed,Object? agents = null,Object? actionLoading = null,}) {
  return _then(SupportReady(
tickets: null == tickets ? _self._tickets : tickets // ignore: cast_nullable_to_non_nullable
as List<SupportTicketModel>,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as SupportTicketModel?,agents: null == agents ? _self._agents : agents // ignore: cast_nullable_to_non_nullable
as List<AdminUserModel>,actionLoading: null == actionLoading ? _self.actionLoading : actionLoading // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class SupportError implements SupportState {
  const SupportError({required this.message});
  

 final  String message;

/// Create a copy of SupportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupportErrorCopyWith<SupportError> get copyWith => _$SupportErrorCopyWithImpl<SupportError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupportError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'SupportState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $SupportErrorCopyWith<$Res> implements $SupportStateCopyWith<$Res> {
  factory $SupportErrorCopyWith(SupportError value, $Res Function(SupportError) _then) = _$SupportErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$SupportErrorCopyWithImpl<$Res>
    implements $SupportErrorCopyWith<$Res> {
  _$SupportErrorCopyWithImpl(this._self, this._then);

  final SupportError _self;
  final $Res Function(SupportError) _then;

/// Create a copy of SupportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(SupportError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SupportActionError implements SupportState {
  const SupportActionError({required this.message});
  

 final  String message;

/// Create a copy of SupportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupportActionErrorCopyWith<SupportActionError> get copyWith => _$SupportActionErrorCopyWithImpl<SupportActionError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupportActionError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'SupportState.actionError(message: $message)';
}


}

/// @nodoc
abstract mixin class $SupportActionErrorCopyWith<$Res> implements $SupportStateCopyWith<$Res> {
  factory $SupportActionErrorCopyWith(SupportActionError value, $Res Function(SupportActionError) _then) = _$SupportActionErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$SupportActionErrorCopyWithImpl<$Res>
    implements $SupportActionErrorCopyWith<$Res> {
  _$SupportActionErrorCopyWithImpl(this._self, this._then);

  final SupportActionError _self;
  final $Res Function(SupportActionError) _then;

/// Create a copy of SupportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(SupportActionError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
