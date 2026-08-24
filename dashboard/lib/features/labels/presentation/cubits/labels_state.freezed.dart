// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'labels_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LabelsState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LabelsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LabelsState()';
}


}

/// @nodoc
class $LabelsStateCopyWith<$Res>  {
$LabelsStateCopyWith(LabelsState _, $Res Function(LabelsState) __);
}


/// Adds pattern-matching-related methods to [LabelsState].
extension LabelsStatePatterns on LabelsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( LabelsLoading value)?  loading,TResult Function( LabelsSuccess value)?  success,TResult Function( LabelsError value)?  error,TResult Function( LabelsSaving value)?  saving,TResult Function( LabelsSaved value)?  saved,TResult Function( LabelsSaveError value)?  saveError,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case LabelsLoading() when loading != null:
return loading(_that);case LabelsSuccess() when success != null:
return success(_that);case LabelsError() when error != null:
return error(_that);case LabelsSaving() when saving != null:
return saving(_that);case LabelsSaved() when saved != null:
return saved(_that);case LabelsSaveError() when saveError != null:
return saveError(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( LabelsLoading value)  loading,required TResult Function( LabelsSuccess value)  success,required TResult Function( LabelsError value)  error,required TResult Function( LabelsSaving value)  saving,required TResult Function( LabelsSaved value)  saved,required TResult Function( LabelsSaveError value)  saveError,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case LabelsLoading():
return loading(_that);case LabelsSuccess():
return success(_that);case LabelsError():
return error(_that);case LabelsSaving():
return saving(_that);case LabelsSaved():
return saved(_that);case LabelsSaveError():
return saveError(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( LabelsLoading value)?  loading,TResult? Function( LabelsSuccess value)?  success,TResult? Function( LabelsError value)?  error,TResult? Function( LabelsSaving value)?  saving,TResult? Function( LabelsSaved value)?  saved,TResult? Function( LabelsSaveError value)?  saveError,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case LabelsLoading() when loading != null:
return loading(_that);case LabelsSuccess() when success != null:
return success(_that);case LabelsError() when error != null:
return error(_that);case LabelsSaving() when saving != null:
return saving(_that);case LabelsSaved() when saved != null:
return saved(_that);case LabelsSaveError() when saveError != null:
return saveError(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<LabelModel> labels)?  success,TResult Function( String message)?  error,TResult Function()?  saving,TResult Function()?  saved,TResult Function( String message)?  saveError,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case LabelsLoading() when loading != null:
return loading();case LabelsSuccess() when success != null:
return success(_that.labels);case LabelsError() when error != null:
return error(_that.message);case LabelsSaving() when saving != null:
return saving();case LabelsSaved() when saved != null:
return saved();case LabelsSaveError() when saveError != null:
return saveError(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<LabelModel> labels)  success,required TResult Function( String message)  error,required TResult Function()  saving,required TResult Function()  saved,required TResult Function( String message)  saveError,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case LabelsLoading():
return loading();case LabelsSuccess():
return success(_that.labels);case LabelsError():
return error(_that.message);case LabelsSaving():
return saving();case LabelsSaved():
return saved();case LabelsSaveError():
return saveError(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<LabelModel> labels)?  success,TResult? Function( String message)?  error,TResult? Function()?  saving,TResult? Function()?  saved,TResult? Function( String message)?  saveError,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case LabelsLoading() when loading != null:
return loading();case LabelsSuccess() when success != null:
return success(_that.labels);case LabelsError() when error != null:
return error(_that.message);case LabelsSaving() when saving != null:
return saving();case LabelsSaved() when saved != null:
return saved();case LabelsSaveError() when saveError != null:
return saveError(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements LabelsState {
  const _Initial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LabelsState.initial()';
}


}




/// @nodoc


class LabelsLoading implements LabelsState {
  const LabelsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LabelsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LabelsState.loading()';
}


}




/// @nodoc


class LabelsSuccess implements LabelsState {
  const LabelsSuccess(final  List<LabelModel> labels): _labels = labels;
  

 final  List<LabelModel> _labels;
 List<LabelModel> get labels {
  if (_labels is EqualUnmodifiableListView) return _labels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_labels);
}


/// Create a copy of LabelsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LabelsSuccessCopyWith<LabelsSuccess> get copyWith => _$LabelsSuccessCopyWithImpl<LabelsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LabelsSuccess&&const DeepCollectionEquality().equals(other._labels, _labels));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_labels));

@override
String toString() {
  return 'LabelsState.success(labels: $labels)';
}


}

/// @nodoc
abstract mixin class $LabelsSuccessCopyWith<$Res> implements $LabelsStateCopyWith<$Res> {
  factory $LabelsSuccessCopyWith(LabelsSuccess value, $Res Function(LabelsSuccess) _then) = _$LabelsSuccessCopyWithImpl;
@useResult
$Res call({
 List<LabelModel> labels
});




}
/// @nodoc
class _$LabelsSuccessCopyWithImpl<$Res>
    implements $LabelsSuccessCopyWith<$Res> {
  _$LabelsSuccessCopyWithImpl(this._self, this._then);

  final LabelsSuccess _self;
  final $Res Function(LabelsSuccess) _then;

/// Create a copy of LabelsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? labels = null,}) {
  return _then(LabelsSuccess(
null == labels ? _self._labels : labels // ignore: cast_nullable_to_non_nullable
as List<LabelModel>,
  ));
}


}

/// @nodoc


class LabelsError implements LabelsState {
  const LabelsError({required this.message});
  

 final  String message;

/// Create a copy of LabelsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LabelsErrorCopyWith<LabelsError> get copyWith => _$LabelsErrorCopyWithImpl<LabelsError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LabelsError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'LabelsState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $LabelsErrorCopyWith<$Res> implements $LabelsStateCopyWith<$Res> {
  factory $LabelsErrorCopyWith(LabelsError value, $Res Function(LabelsError) _then) = _$LabelsErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$LabelsErrorCopyWithImpl<$Res>
    implements $LabelsErrorCopyWith<$Res> {
  _$LabelsErrorCopyWithImpl(this._self, this._then);

  final LabelsError _self;
  final $Res Function(LabelsError) _then;

/// Create a copy of LabelsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(LabelsError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class LabelsSaving implements LabelsState {
  const LabelsSaving();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LabelsSaving);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LabelsState.saving()';
}


}




/// @nodoc


class LabelsSaved implements LabelsState {
  const LabelsSaved();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LabelsSaved);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LabelsState.saved()';
}


}




/// @nodoc


class LabelsSaveError implements LabelsState {
  const LabelsSaveError({required this.message});
  

 final  String message;

/// Create a copy of LabelsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LabelsSaveErrorCopyWith<LabelsSaveError> get copyWith => _$LabelsSaveErrorCopyWithImpl<LabelsSaveError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LabelsSaveError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'LabelsState.saveError(message: $message)';
}


}

/// @nodoc
abstract mixin class $LabelsSaveErrorCopyWith<$Res> implements $LabelsStateCopyWith<$Res> {
  factory $LabelsSaveErrorCopyWith(LabelsSaveError value, $Res Function(LabelsSaveError) _then) = _$LabelsSaveErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$LabelsSaveErrorCopyWithImpl<$Res>
    implements $LabelsSaveErrorCopyWith<$Res> {
  _$LabelsSaveErrorCopyWithImpl(this._self, this._then);

  final LabelsSaveError _self;
  final $Res Function(LabelsSaveError) _then;

/// Create a copy of LabelsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(LabelsSaveError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
