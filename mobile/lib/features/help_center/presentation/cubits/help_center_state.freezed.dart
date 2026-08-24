// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'help_center_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HelpCenterState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HelpCenterState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HelpCenterState()';
}


}

/// @nodoc
class $HelpCenterStateCopyWith<$Res>  {
$HelpCenterStateCopyWith(HelpCenterState _, $Res Function(HelpCenterState) __);
}


/// Adds pattern-matching-related methods to [HelpCenterState].
extension HelpCenterStatePatterns on HelpCenterState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( _ContactInfoLoading value)?  contactInfoLoading,TResult Function( _ContactInfoSuccess value)?  contactInfoSuccess,TResult Function( _ContactInfoError value)?  contactInfoError,TResult Function( _OrderValidationLoading value)?  orderValidationLoading,TResult Function( _OrderValidationSuccess value)?  orderValidationSuccess,TResult Function( _OrderValidationError value)?  orderValidationError,TResult Function( _UserOrdersLoadLoading value)?  userOrdersLoadLoading,TResult Function( _UserOrdersLoadSuccess value)?  userOrdersLoadSuccess,TResult Function( _UserOrdersLoadError value)?  userOrdersLoadError,TResult Function( _OrderSelected value)?  orderSelected,TResult Function( _OrderDetailsLoading value)?  orderDetailsLoading,TResult Function( _OrderDetailsSuccess value)?  orderDetailsSuccess,TResult Function( _OrderDetailsError value)?  orderDetailsError,TResult Function( _ImageUploadLoading value)?  imageUploadLoading,TResult Function( _ImageUploadSuccess value)?  imageUploadSuccess,TResult Function( _ImageUploadError value)?  imageUploadError,TResult Function( _ImageFilePicked value)?  imageFilePicked,TResult Function( _ItemIndexSelected value)?  itemIndexSelected,TResult Function( _ResolutionSelected value)?  resolutionSelected,TResult Function( _IssueSubmitting value)?  issueSubmitting,TResult Function( _IssueSubmitSuccess value)?  issueSubmitSuccess,TResult Function( _IssueSubmitError value)?  issueSubmitError,TResult Function( _CancelSubmitting value)?  cancelSubmitting,TResult Function( _CancelSubmitSuccess value)?  cancelSubmitSuccess,TResult Function( _CancelSubmitError value)?  cancelSubmitError,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _ContactInfoLoading() when contactInfoLoading != null:
return contactInfoLoading(_that);case _ContactInfoSuccess() when contactInfoSuccess != null:
return contactInfoSuccess(_that);case _ContactInfoError() when contactInfoError != null:
return contactInfoError(_that);case _OrderValidationLoading() when orderValidationLoading != null:
return orderValidationLoading(_that);case _OrderValidationSuccess() when orderValidationSuccess != null:
return orderValidationSuccess(_that);case _OrderValidationError() when orderValidationError != null:
return orderValidationError(_that);case _UserOrdersLoadLoading() when userOrdersLoadLoading != null:
return userOrdersLoadLoading(_that);case _UserOrdersLoadSuccess() when userOrdersLoadSuccess != null:
return userOrdersLoadSuccess(_that);case _UserOrdersLoadError() when userOrdersLoadError != null:
return userOrdersLoadError(_that);case _OrderSelected() when orderSelected != null:
return orderSelected(_that);case _OrderDetailsLoading() when orderDetailsLoading != null:
return orderDetailsLoading(_that);case _OrderDetailsSuccess() when orderDetailsSuccess != null:
return orderDetailsSuccess(_that);case _OrderDetailsError() when orderDetailsError != null:
return orderDetailsError(_that);case _ImageUploadLoading() when imageUploadLoading != null:
return imageUploadLoading(_that);case _ImageUploadSuccess() when imageUploadSuccess != null:
return imageUploadSuccess(_that);case _ImageUploadError() when imageUploadError != null:
return imageUploadError(_that);case _ImageFilePicked() when imageFilePicked != null:
return imageFilePicked(_that);case _ItemIndexSelected() when itemIndexSelected != null:
return itemIndexSelected(_that);case _ResolutionSelected() when resolutionSelected != null:
return resolutionSelected(_that);case _IssueSubmitting() when issueSubmitting != null:
return issueSubmitting(_that);case _IssueSubmitSuccess() when issueSubmitSuccess != null:
return issueSubmitSuccess(_that);case _IssueSubmitError() when issueSubmitError != null:
return issueSubmitError(_that);case _CancelSubmitting() when cancelSubmitting != null:
return cancelSubmitting(_that);case _CancelSubmitSuccess() when cancelSubmitSuccess != null:
return cancelSubmitSuccess(_that);case _CancelSubmitError() when cancelSubmitError != null:
return cancelSubmitError(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( _ContactInfoLoading value)  contactInfoLoading,required TResult Function( _ContactInfoSuccess value)  contactInfoSuccess,required TResult Function( _ContactInfoError value)  contactInfoError,required TResult Function( _OrderValidationLoading value)  orderValidationLoading,required TResult Function( _OrderValidationSuccess value)  orderValidationSuccess,required TResult Function( _OrderValidationError value)  orderValidationError,required TResult Function( _UserOrdersLoadLoading value)  userOrdersLoadLoading,required TResult Function( _UserOrdersLoadSuccess value)  userOrdersLoadSuccess,required TResult Function( _UserOrdersLoadError value)  userOrdersLoadError,required TResult Function( _OrderSelected value)  orderSelected,required TResult Function( _OrderDetailsLoading value)  orderDetailsLoading,required TResult Function( _OrderDetailsSuccess value)  orderDetailsSuccess,required TResult Function( _OrderDetailsError value)  orderDetailsError,required TResult Function( _ImageUploadLoading value)  imageUploadLoading,required TResult Function( _ImageUploadSuccess value)  imageUploadSuccess,required TResult Function( _ImageUploadError value)  imageUploadError,required TResult Function( _ImageFilePicked value)  imageFilePicked,required TResult Function( _ItemIndexSelected value)  itemIndexSelected,required TResult Function( _ResolutionSelected value)  resolutionSelected,required TResult Function( _IssueSubmitting value)  issueSubmitting,required TResult Function( _IssueSubmitSuccess value)  issueSubmitSuccess,required TResult Function( _IssueSubmitError value)  issueSubmitError,required TResult Function( _CancelSubmitting value)  cancelSubmitting,required TResult Function( _CancelSubmitSuccess value)  cancelSubmitSuccess,required TResult Function( _CancelSubmitError value)  cancelSubmitError,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case _ContactInfoLoading():
return contactInfoLoading(_that);case _ContactInfoSuccess():
return contactInfoSuccess(_that);case _ContactInfoError():
return contactInfoError(_that);case _OrderValidationLoading():
return orderValidationLoading(_that);case _OrderValidationSuccess():
return orderValidationSuccess(_that);case _OrderValidationError():
return orderValidationError(_that);case _UserOrdersLoadLoading():
return userOrdersLoadLoading(_that);case _UserOrdersLoadSuccess():
return userOrdersLoadSuccess(_that);case _UserOrdersLoadError():
return userOrdersLoadError(_that);case _OrderSelected():
return orderSelected(_that);case _OrderDetailsLoading():
return orderDetailsLoading(_that);case _OrderDetailsSuccess():
return orderDetailsSuccess(_that);case _OrderDetailsError():
return orderDetailsError(_that);case _ImageUploadLoading():
return imageUploadLoading(_that);case _ImageUploadSuccess():
return imageUploadSuccess(_that);case _ImageUploadError():
return imageUploadError(_that);case _ImageFilePicked():
return imageFilePicked(_that);case _ItemIndexSelected():
return itemIndexSelected(_that);case _ResolutionSelected():
return resolutionSelected(_that);case _IssueSubmitting():
return issueSubmitting(_that);case _IssueSubmitSuccess():
return issueSubmitSuccess(_that);case _IssueSubmitError():
return issueSubmitError(_that);case _CancelSubmitting():
return cancelSubmitting(_that);case _CancelSubmitSuccess():
return cancelSubmitSuccess(_that);case _CancelSubmitError():
return cancelSubmitError(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( _ContactInfoLoading value)?  contactInfoLoading,TResult? Function( _ContactInfoSuccess value)?  contactInfoSuccess,TResult? Function( _ContactInfoError value)?  contactInfoError,TResult? Function( _OrderValidationLoading value)?  orderValidationLoading,TResult? Function( _OrderValidationSuccess value)?  orderValidationSuccess,TResult? Function( _OrderValidationError value)?  orderValidationError,TResult? Function( _UserOrdersLoadLoading value)?  userOrdersLoadLoading,TResult? Function( _UserOrdersLoadSuccess value)?  userOrdersLoadSuccess,TResult? Function( _UserOrdersLoadError value)?  userOrdersLoadError,TResult? Function( _OrderSelected value)?  orderSelected,TResult? Function( _OrderDetailsLoading value)?  orderDetailsLoading,TResult? Function( _OrderDetailsSuccess value)?  orderDetailsSuccess,TResult? Function( _OrderDetailsError value)?  orderDetailsError,TResult? Function( _ImageUploadLoading value)?  imageUploadLoading,TResult? Function( _ImageUploadSuccess value)?  imageUploadSuccess,TResult? Function( _ImageUploadError value)?  imageUploadError,TResult? Function( _ImageFilePicked value)?  imageFilePicked,TResult? Function( _ItemIndexSelected value)?  itemIndexSelected,TResult? Function( _ResolutionSelected value)?  resolutionSelected,TResult? Function( _IssueSubmitting value)?  issueSubmitting,TResult? Function( _IssueSubmitSuccess value)?  issueSubmitSuccess,TResult? Function( _IssueSubmitError value)?  issueSubmitError,TResult? Function( _CancelSubmitting value)?  cancelSubmitting,TResult? Function( _CancelSubmitSuccess value)?  cancelSubmitSuccess,TResult? Function( _CancelSubmitError value)?  cancelSubmitError,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _ContactInfoLoading() when contactInfoLoading != null:
return contactInfoLoading(_that);case _ContactInfoSuccess() when contactInfoSuccess != null:
return contactInfoSuccess(_that);case _ContactInfoError() when contactInfoError != null:
return contactInfoError(_that);case _OrderValidationLoading() when orderValidationLoading != null:
return orderValidationLoading(_that);case _OrderValidationSuccess() when orderValidationSuccess != null:
return orderValidationSuccess(_that);case _OrderValidationError() when orderValidationError != null:
return orderValidationError(_that);case _UserOrdersLoadLoading() when userOrdersLoadLoading != null:
return userOrdersLoadLoading(_that);case _UserOrdersLoadSuccess() when userOrdersLoadSuccess != null:
return userOrdersLoadSuccess(_that);case _UserOrdersLoadError() when userOrdersLoadError != null:
return userOrdersLoadError(_that);case _OrderSelected() when orderSelected != null:
return orderSelected(_that);case _OrderDetailsLoading() when orderDetailsLoading != null:
return orderDetailsLoading(_that);case _OrderDetailsSuccess() when orderDetailsSuccess != null:
return orderDetailsSuccess(_that);case _OrderDetailsError() when orderDetailsError != null:
return orderDetailsError(_that);case _ImageUploadLoading() when imageUploadLoading != null:
return imageUploadLoading(_that);case _ImageUploadSuccess() when imageUploadSuccess != null:
return imageUploadSuccess(_that);case _ImageUploadError() when imageUploadError != null:
return imageUploadError(_that);case _ImageFilePicked() when imageFilePicked != null:
return imageFilePicked(_that);case _ItemIndexSelected() when itemIndexSelected != null:
return itemIndexSelected(_that);case _ResolutionSelected() when resolutionSelected != null:
return resolutionSelected(_that);case _IssueSubmitting() when issueSubmitting != null:
return issueSubmitting(_that);case _IssueSubmitSuccess() when issueSubmitSuccess != null:
return issueSubmitSuccess(_that);case _IssueSubmitError() when issueSubmitError != null:
return issueSubmitError(_that);case _CancelSubmitting() when cancelSubmitting != null:
return cancelSubmitting(_that);case _CancelSubmitSuccess() when cancelSubmitSuccess != null:
return cancelSubmitSuccess(_that);case _CancelSubmitError() when cancelSubmitError != null:
return cancelSubmitError(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  contactInfoLoading,TResult Function( ContactInfoModel contactInfo)?  contactInfoSuccess,TResult Function( String message)?  contactInfoError,TResult Function()?  orderValidationLoading,TResult Function( OrderValidationModel order)?  orderValidationSuccess,TResult Function( String message)?  orderValidationError,TResult Function()?  userOrdersLoadLoading,TResult Function( List<OrderPreviewModel> orders)?  userOrdersLoadSuccess,TResult Function( String message)?  userOrdersLoadError,TResult Function( OrderPreviewModel order)?  orderSelected,TResult Function()?  orderDetailsLoading,TResult Function( OrderValidationModel details)?  orderDetailsSuccess,TResult Function( String message)?  orderDetailsError,TResult Function()?  imageUploadLoading,TResult Function( UploadedFile file)?  imageUploadSuccess,TResult Function( String message)?  imageUploadError,TResult Function()?  imageFilePicked,TResult Function( int index)?  itemIndexSelected,TResult Function( WrongItemResolution resolution)?  resolutionSelected,TResult Function()?  issueSubmitting,TResult Function( OrderIssueModel issue)?  issueSubmitSuccess,TResult Function( String message)?  issueSubmitError,TResult Function()?  cancelSubmitting,TResult Function( CancelledOrderModel order)?  cancelSubmitSuccess,TResult Function( String message)?  cancelSubmitError,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _ContactInfoLoading() when contactInfoLoading != null:
return contactInfoLoading();case _ContactInfoSuccess() when contactInfoSuccess != null:
return contactInfoSuccess(_that.contactInfo);case _ContactInfoError() when contactInfoError != null:
return contactInfoError(_that.message);case _OrderValidationLoading() when orderValidationLoading != null:
return orderValidationLoading();case _OrderValidationSuccess() when orderValidationSuccess != null:
return orderValidationSuccess(_that.order);case _OrderValidationError() when orderValidationError != null:
return orderValidationError(_that.message);case _UserOrdersLoadLoading() when userOrdersLoadLoading != null:
return userOrdersLoadLoading();case _UserOrdersLoadSuccess() when userOrdersLoadSuccess != null:
return userOrdersLoadSuccess(_that.orders);case _UserOrdersLoadError() when userOrdersLoadError != null:
return userOrdersLoadError(_that.message);case _OrderSelected() when orderSelected != null:
return orderSelected(_that.order);case _OrderDetailsLoading() when orderDetailsLoading != null:
return orderDetailsLoading();case _OrderDetailsSuccess() when orderDetailsSuccess != null:
return orderDetailsSuccess(_that.details);case _OrderDetailsError() when orderDetailsError != null:
return orderDetailsError(_that.message);case _ImageUploadLoading() when imageUploadLoading != null:
return imageUploadLoading();case _ImageUploadSuccess() when imageUploadSuccess != null:
return imageUploadSuccess(_that.file);case _ImageUploadError() when imageUploadError != null:
return imageUploadError(_that.message);case _ImageFilePicked() when imageFilePicked != null:
return imageFilePicked();case _ItemIndexSelected() when itemIndexSelected != null:
return itemIndexSelected(_that.index);case _ResolutionSelected() when resolutionSelected != null:
return resolutionSelected(_that.resolution);case _IssueSubmitting() when issueSubmitting != null:
return issueSubmitting();case _IssueSubmitSuccess() when issueSubmitSuccess != null:
return issueSubmitSuccess(_that.issue);case _IssueSubmitError() when issueSubmitError != null:
return issueSubmitError(_that.message);case _CancelSubmitting() when cancelSubmitting != null:
return cancelSubmitting();case _CancelSubmitSuccess() when cancelSubmitSuccess != null:
return cancelSubmitSuccess(_that.order);case _CancelSubmitError() when cancelSubmitError != null:
return cancelSubmitError(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  contactInfoLoading,required TResult Function( ContactInfoModel contactInfo)  contactInfoSuccess,required TResult Function( String message)  contactInfoError,required TResult Function()  orderValidationLoading,required TResult Function( OrderValidationModel order)  orderValidationSuccess,required TResult Function( String message)  orderValidationError,required TResult Function()  userOrdersLoadLoading,required TResult Function( List<OrderPreviewModel> orders)  userOrdersLoadSuccess,required TResult Function( String message)  userOrdersLoadError,required TResult Function( OrderPreviewModel order)  orderSelected,required TResult Function()  orderDetailsLoading,required TResult Function( OrderValidationModel details)  orderDetailsSuccess,required TResult Function( String message)  orderDetailsError,required TResult Function()  imageUploadLoading,required TResult Function( UploadedFile file)  imageUploadSuccess,required TResult Function( String message)  imageUploadError,required TResult Function()  imageFilePicked,required TResult Function( int index)  itemIndexSelected,required TResult Function( WrongItemResolution resolution)  resolutionSelected,required TResult Function()  issueSubmitting,required TResult Function( OrderIssueModel issue)  issueSubmitSuccess,required TResult Function( String message)  issueSubmitError,required TResult Function()  cancelSubmitting,required TResult Function( CancelledOrderModel order)  cancelSubmitSuccess,required TResult Function( String message)  cancelSubmitError,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _ContactInfoLoading():
return contactInfoLoading();case _ContactInfoSuccess():
return contactInfoSuccess(_that.contactInfo);case _ContactInfoError():
return contactInfoError(_that.message);case _OrderValidationLoading():
return orderValidationLoading();case _OrderValidationSuccess():
return orderValidationSuccess(_that.order);case _OrderValidationError():
return orderValidationError(_that.message);case _UserOrdersLoadLoading():
return userOrdersLoadLoading();case _UserOrdersLoadSuccess():
return userOrdersLoadSuccess(_that.orders);case _UserOrdersLoadError():
return userOrdersLoadError(_that.message);case _OrderSelected():
return orderSelected(_that.order);case _OrderDetailsLoading():
return orderDetailsLoading();case _OrderDetailsSuccess():
return orderDetailsSuccess(_that.details);case _OrderDetailsError():
return orderDetailsError(_that.message);case _ImageUploadLoading():
return imageUploadLoading();case _ImageUploadSuccess():
return imageUploadSuccess(_that.file);case _ImageUploadError():
return imageUploadError(_that.message);case _ImageFilePicked():
return imageFilePicked();case _ItemIndexSelected():
return itemIndexSelected(_that.index);case _ResolutionSelected():
return resolutionSelected(_that.resolution);case _IssueSubmitting():
return issueSubmitting();case _IssueSubmitSuccess():
return issueSubmitSuccess(_that.issue);case _IssueSubmitError():
return issueSubmitError(_that.message);case _CancelSubmitting():
return cancelSubmitting();case _CancelSubmitSuccess():
return cancelSubmitSuccess(_that.order);case _CancelSubmitError():
return cancelSubmitError(_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  contactInfoLoading,TResult? Function( ContactInfoModel contactInfo)?  contactInfoSuccess,TResult? Function( String message)?  contactInfoError,TResult? Function()?  orderValidationLoading,TResult? Function( OrderValidationModel order)?  orderValidationSuccess,TResult? Function( String message)?  orderValidationError,TResult? Function()?  userOrdersLoadLoading,TResult? Function( List<OrderPreviewModel> orders)?  userOrdersLoadSuccess,TResult? Function( String message)?  userOrdersLoadError,TResult? Function( OrderPreviewModel order)?  orderSelected,TResult? Function()?  orderDetailsLoading,TResult? Function( OrderValidationModel details)?  orderDetailsSuccess,TResult? Function( String message)?  orderDetailsError,TResult? Function()?  imageUploadLoading,TResult? Function( UploadedFile file)?  imageUploadSuccess,TResult? Function( String message)?  imageUploadError,TResult? Function()?  imageFilePicked,TResult? Function( int index)?  itemIndexSelected,TResult? Function( WrongItemResolution resolution)?  resolutionSelected,TResult? Function()?  issueSubmitting,TResult? Function( OrderIssueModel issue)?  issueSubmitSuccess,TResult? Function( String message)?  issueSubmitError,TResult? Function()?  cancelSubmitting,TResult? Function( CancelledOrderModel order)?  cancelSubmitSuccess,TResult? Function( String message)?  cancelSubmitError,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _ContactInfoLoading() when contactInfoLoading != null:
return contactInfoLoading();case _ContactInfoSuccess() when contactInfoSuccess != null:
return contactInfoSuccess(_that.contactInfo);case _ContactInfoError() when contactInfoError != null:
return contactInfoError(_that.message);case _OrderValidationLoading() when orderValidationLoading != null:
return orderValidationLoading();case _OrderValidationSuccess() when orderValidationSuccess != null:
return orderValidationSuccess(_that.order);case _OrderValidationError() when orderValidationError != null:
return orderValidationError(_that.message);case _UserOrdersLoadLoading() when userOrdersLoadLoading != null:
return userOrdersLoadLoading();case _UserOrdersLoadSuccess() when userOrdersLoadSuccess != null:
return userOrdersLoadSuccess(_that.orders);case _UserOrdersLoadError() when userOrdersLoadError != null:
return userOrdersLoadError(_that.message);case _OrderSelected() when orderSelected != null:
return orderSelected(_that.order);case _OrderDetailsLoading() when orderDetailsLoading != null:
return orderDetailsLoading();case _OrderDetailsSuccess() when orderDetailsSuccess != null:
return orderDetailsSuccess(_that.details);case _OrderDetailsError() when orderDetailsError != null:
return orderDetailsError(_that.message);case _ImageUploadLoading() when imageUploadLoading != null:
return imageUploadLoading();case _ImageUploadSuccess() when imageUploadSuccess != null:
return imageUploadSuccess(_that.file);case _ImageUploadError() when imageUploadError != null:
return imageUploadError(_that.message);case _ImageFilePicked() when imageFilePicked != null:
return imageFilePicked();case _ItemIndexSelected() when itemIndexSelected != null:
return itemIndexSelected(_that.index);case _ResolutionSelected() when resolutionSelected != null:
return resolutionSelected(_that.resolution);case _IssueSubmitting() when issueSubmitting != null:
return issueSubmitting();case _IssueSubmitSuccess() when issueSubmitSuccess != null:
return issueSubmitSuccess(_that.issue);case _IssueSubmitError() when issueSubmitError != null:
return issueSubmitError(_that.message);case _CancelSubmitting() when cancelSubmitting != null:
return cancelSubmitting();case _CancelSubmitSuccess() when cancelSubmitSuccess != null:
return cancelSubmitSuccess(_that.order);case _CancelSubmitError() when cancelSubmitError != null:
return cancelSubmitError(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements HelpCenterState {
  const _Initial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HelpCenterState.initial()';
}


}




/// @nodoc


class _ContactInfoLoading implements HelpCenterState {
  const _ContactInfoLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactInfoLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HelpCenterState.contactInfoLoading()';
}


}




/// @nodoc


class _ContactInfoSuccess implements HelpCenterState {
  const _ContactInfoSuccess(this.contactInfo);
  

 final  ContactInfoModel contactInfo;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactInfoSuccessCopyWith<_ContactInfoSuccess> get copyWith => __$ContactInfoSuccessCopyWithImpl<_ContactInfoSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactInfoSuccess&&(identical(other.contactInfo, contactInfo) || other.contactInfo == contactInfo));
}


@override
int get hashCode => Object.hash(runtimeType,contactInfo);

@override
String toString() {
  return 'HelpCenterState.contactInfoSuccess(contactInfo: $contactInfo)';
}


}

/// @nodoc
abstract mixin class _$ContactInfoSuccessCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
  factory _$ContactInfoSuccessCopyWith(_ContactInfoSuccess value, $Res Function(_ContactInfoSuccess) _then) = __$ContactInfoSuccessCopyWithImpl;
@useResult
$Res call({
 ContactInfoModel contactInfo
});




}
/// @nodoc
class __$ContactInfoSuccessCopyWithImpl<$Res>
    implements _$ContactInfoSuccessCopyWith<$Res> {
  __$ContactInfoSuccessCopyWithImpl(this._self, this._then);

  final _ContactInfoSuccess _self;
  final $Res Function(_ContactInfoSuccess) _then;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? contactInfo = null,}) {
  return _then(_ContactInfoSuccess(
null == contactInfo ? _self.contactInfo : contactInfo // ignore: cast_nullable_to_non_nullable
as ContactInfoModel,
  ));
}


}

/// @nodoc


class _ContactInfoError implements HelpCenterState {
  const _ContactInfoError({required this.message});
  

 final  String message;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactInfoErrorCopyWith<_ContactInfoError> get copyWith => __$ContactInfoErrorCopyWithImpl<_ContactInfoError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactInfoError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'HelpCenterState.contactInfoError(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ContactInfoErrorCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
  factory _$ContactInfoErrorCopyWith(_ContactInfoError value, $Res Function(_ContactInfoError) _then) = __$ContactInfoErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class __$ContactInfoErrorCopyWithImpl<$Res>
    implements _$ContactInfoErrorCopyWith<$Res> {
  __$ContactInfoErrorCopyWithImpl(this._self, this._then);

  final _ContactInfoError _self;
  final $Res Function(_ContactInfoError) _then;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_ContactInfoError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _OrderValidationLoading implements HelpCenterState {
  const _OrderValidationLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderValidationLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HelpCenterState.orderValidationLoading()';
}


}




/// @nodoc


class _OrderValidationSuccess implements HelpCenterState {
  const _OrderValidationSuccess(this.order);
  

 final  OrderValidationModel order;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderValidationSuccessCopyWith<_OrderValidationSuccess> get copyWith => __$OrderValidationSuccessCopyWithImpl<_OrderValidationSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderValidationSuccess&&(identical(other.order, order) || other.order == order));
}


@override
int get hashCode => Object.hash(runtimeType,order);

@override
String toString() {
  return 'HelpCenterState.orderValidationSuccess(order: $order)';
}


}

/// @nodoc
abstract mixin class _$OrderValidationSuccessCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
  factory _$OrderValidationSuccessCopyWith(_OrderValidationSuccess value, $Res Function(_OrderValidationSuccess) _then) = __$OrderValidationSuccessCopyWithImpl;
@useResult
$Res call({
 OrderValidationModel order
});




}
/// @nodoc
class __$OrderValidationSuccessCopyWithImpl<$Res>
    implements _$OrderValidationSuccessCopyWith<$Res> {
  __$OrderValidationSuccessCopyWithImpl(this._self, this._then);

  final _OrderValidationSuccess _self;
  final $Res Function(_OrderValidationSuccess) _then;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? order = null,}) {
  return _then(_OrderValidationSuccess(
null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as OrderValidationModel,
  ));
}


}

/// @nodoc


class _OrderValidationError implements HelpCenterState {
  const _OrderValidationError({required this.message});
  

 final  String message;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderValidationErrorCopyWith<_OrderValidationError> get copyWith => __$OrderValidationErrorCopyWithImpl<_OrderValidationError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderValidationError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'HelpCenterState.orderValidationError(message: $message)';
}


}

/// @nodoc
abstract mixin class _$OrderValidationErrorCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
  factory _$OrderValidationErrorCopyWith(_OrderValidationError value, $Res Function(_OrderValidationError) _then) = __$OrderValidationErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class __$OrderValidationErrorCopyWithImpl<$Res>
    implements _$OrderValidationErrorCopyWith<$Res> {
  __$OrderValidationErrorCopyWithImpl(this._self, this._then);

  final _OrderValidationError _self;
  final $Res Function(_OrderValidationError) _then;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_OrderValidationError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _UserOrdersLoadLoading implements HelpCenterState {
  const _UserOrdersLoadLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserOrdersLoadLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HelpCenterState.userOrdersLoadLoading()';
}


}




/// @nodoc


class _UserOrdersLoadSuccess implements HelpCenterState {
  const _UserOrdersLoadSuccess(final  List<OrderPreviewModel> orders): _orders = orders;
  

 final  List<OrderPreviewModel> _orders;
 List<OrderPreviewModel> get orders {
  if (_orders is EqualUnmodifiableListView) return _orders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_orders);
}


/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserOrdersLoadSuccessCopyWith<_UserOrdersLoadSuccess> get copyWith => __$UserOrdersLoadSuccessCopyWithImpl<_UserOrdersLoadSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserOrdersLoadSuccess&&const DeepCollectionEquality().equals(other._orders, _orders));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_orders));

@override
String toString() {
  return 'HelpCenterState.userOrdersLoadSuccess(orders: $orders)';
}


}

/// @nodoc
abstract mixin class _$UserOrdersLoadSuccessCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
  factory _$UserOrdersLoadSuccessCopyWith(_UserOrdersLoadSuccess value, $Res Function(_UserOrdersLoadSuccess) _then) = __$UserOrdersLoadSuccessCopyWithImpl;
@useResult
$Res call({
 List<OrderPreviewModel> orders
});




}
/// @nodoc
class __$UserOrdersLoadSuccessCopyWithImpl<$Res>
    implements _$UserOrdersLoadSuccessCopyWith<$Res> {
  __$UserOrdersLoadSuccessCopyWithImpl(this._self, this._then);

  final _UserOrdersLoadSuccess _self;
  final $Res Function(_UserOrdersLoadSuccess) _then;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? orders = null,}) {
  return _then(_UserOrdersLoadSuccess(
null == orders ? _self._orders : orders // ignore: cast_nullable_to_non_nullable
as List<OrderPreviewModel>,
  ));
}


}

/// @nodoc


class _UserOrdersLoadError implements HelpCenterState {
  const _UserOrdersLoadError({required this.message});
  

 final  String message;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserOrdersLoadErrorCopyWith<_UserOrdersLoadError> get copyWith => __$UserOrdersLoadErrorCopyWithImpl<_UserOrdersLoadError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserOrdersLoadError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'HelpCenterState.userOrdersLoadError(message: $message)';
}


}

/// @nodoc
abstract mixin class _$UserOrdersLoadErrorCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
  factory _$UserOrdersLoadErrorCopyWith(_UserOrdersLoadError value, $Res Function(_UserOrdersLoadError) _then) = __$UserOrdersLoadErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class __$UserOrdersLoadErrorCopyWithImpl<$Res>
    implements _$UserOrdersLoadErrorCopyWith<$Res> {
  __$UserOrdersLoadErrorCopyWithImpl(this._self, this._then);

  final _UserOrdersLoadError _self;
  final $Res Function(_UserOrdersLoadError) _then;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_UserOrdersLoadError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _OrderSelected implements HelpCenterState {
  const _OrderSelected(this.order);
  

 final  OrderPreviewModel order;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderSelectedCopyWith<_OrderSelected> get copyWith => __$OrderSelectedCopyWithImpl<_OrderSelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderSelected&&(identical(other.order, order) || other.order == order));
}


@override
int get hashCode => Object.hash(runtimeType,order);

@override
String toString() {
  return 'HelpCenterState.orderSelected(order: $order)';
}


}

/// @nodoc
abstract mixin class _$OrderSelectedCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
  factory _$OrderSelectedCopyWith(_OrderSelected value, $Res Function(_OrderSelected) _then) = __$OrderSelectedCopyWithImpl;
@useResult
$Res call({
 OrderPreviewModel order
});




}
/// @nodoc
class __$OrderSelectedCopyWithImpl<$Res>
    implements _$OrderSelectedCopyWith<$Res> {
  __$OrderSelectedCopyWithImpl(this._self, this._then);

  final _OrderSelected _self;
  final $Res Function(_OrderSelected) _then;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? order = null,}) {
  return _then(_OrderSelected(
null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as OrderPreviewModel,
  ));
}


}

/// @nodoc


class _OrderDetailsLoading implements HelpCenterState {
  const _OrderDetailsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderDetailsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HelpCenterState.orderDetailsLoading()';
}


}




/// @nodoc


class _OrderDetailsSuccess implements HelpCenterState {
  const _OrderDetailsSuccess(this.details);
  

 final  OrderValidationModel details;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderDetailsSuccessCopyWith<_OrderDetailsSuccess> get copyWith => __$OrderDetailsSuccessCopyWithImpl<_OrderDetailsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderDetailsSuccess&&(identical(other.details, details) || other.details == details));
}


@override
int get hashCode => Object.hash(runtimeType,details);

@override
String toString() {
  return 'HelpCenterState.orderDetailsSuccess(details: $details)';
}


}

/// @nodoc
abstract mixin class _$OrderDetailsSuccessCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
  factory _$OrderDetailsSuccessCopyWith(_OrderDetailsSuccess value, $Res Function(_OrderDetailsSuccess) _then) = __$OrderDetailsSuccessCopyWithImpl;
@useResult
$Res call({
 OrderValidationModel details
});




}
/// @nodoc
class __$OrderDetailsSuccessCopyWithImpl<$Res>
    implements _$OrderDetailsSuccessCopyWith<$Res> {
  __$OrderDetailsSuccessCopyWithImpl(this._self, this._then);

  final _OrderDetailsSuccess _self;
  final $Res Function(_OrderDetailsSuccess) _then;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? details = null,}) {
  return _then(_OrderDetailsSuccess(
null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as OrderValidationModel,
  ));
}


}

/// @nodoc


class _OrderDetailsError implements HelpCenterState {
  const _OrderDetailsError({required this.message});
  

 final  String message;

/// Create a copy of HelpCenterState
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
  return 'HelpCenterState.orderDetailsError(message: $message)';
}


}

/// @nodoc
abstract mixin class _$OrderDetailsErrorCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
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

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_OrderDetailsError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _ImageUploadLoading implements HelpCenterState {
  const _ImageUploadLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageUploadLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HelpCenterState.imageUploadLoading()';
}


}




/// @nodoc


class _ImageUploadSuccess implements HelpCenterState {
  const _ImageUploadSuccess(this.file);
  

 final  UploadedFile file;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageUploadSuccessCopyWith<_ImageUploadSuccess> get copyWith => __$ImageUploadSuccessCopyWithImpl<_ImageUploadSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageUploadSuccess&&(identical(other.file, file) || other.file == file));
}


@override
int get hashCode => Object.hash(runtimeType,file);

@override
String toString() {
  return 'HelpCenterState.imageUploadSuccess(file: $file)';
}


}

/// @nodoc
abstract mixin class _$ImageUploadSuccessCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
  factory _$ImageUploadSuccessCopyWith(_ImageUploadSuccess value, $Res Function(_ImageUploadSuccess) _then) = __$ImageUploadSuccessCopyWithImpl;
@useResult
$Res call({
 UploadedFile file
});




}
/// @nodoc
class __$ImageUploadSuccessCopyWithImpl<$Res>
    implements _$ImageUploadSuccessCopyWith<$Res> {
  __$ImageUploadSuccessCopyWithImpl(this._self, this._then);

  final _ImageUploadSuccess _self;
  final $Res Function(_ImageUploadSuccess) _then;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? file = null,}) {
  return _then(_ImageUploadSuccess(
null == file ? _self.file : file // ignore: cast_nullable_to_non_nullable
as UploadedFile,
  ));
}


}

/// @nodoc


class _ImageUploadError implements HelpCenterState {
  const _ImageUploadError({required this.message});
  

 final  String message;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageUploadErrorCopyWith<_ImageUploadError> get copyWith => __$ImageUploadErrorCopyWithImpl<_ImageUploadError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageUploadError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'HelpCenterState.imageUploadError(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ImageUploadErrorCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
  factory _$ImageUploadErrorCopyWith(_ImageUploadError value, $Res Function(_ImageUploadError) _then) = __$ImageUploadErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class __$ImageUploadErrorCopyWithImpl<$Res>
    implements _$ImageUploadErrorCopyWith<$Res> {
  __$ImageUploadErrorCopyWithImpl(this._self, this._then);

  final _ImageUploadError _self;
  final $Res Function(_ImageUploadError) _then;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_ImageUploadError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _ImageFilePicked implements HelpCenterState {
  const _ImageFilePicked();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageFilePicked);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HelpCenterState.imageFilePicked()';
}


}




/// @nodoc


class _ItemIndexSelected implements HelpCenterState {
  const _ItemIndexSelected(this.index);
  

 final  int index;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemIndexSelectedCopyWith<_ItemIndexSelected> get copyWith => __$ItemIndexSelectedCopyWithImpl<_ItemIndexSelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemIndexSelected&&(identical(other.index, index) || other.index == index));
}


@override
int get hashCode => Object.hash(runtimeType,index);

@override
String toString() {
  return 'HelpCenterState.itemIndexSelected(index: $index)';
}


}

/// @nodoc
abstract mixin class _$ItemIndexSelectedCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
  factory _$ItemIndexSelectedCopyWith(_ItemIndexSelected value, $Res Function(_ItemIndexSelected) _then) = __$ItemIndexSelectedCopyWithImpl;
@useResult
$Res call({
 int index
});




}
/// @nodoc
class __$ItemIndexSelectedCopyWithImpl<$Res>
    implements _$ItemIndexSelectedCopyWith<$Res> {
  __$ItemIndexSelectedCopyWithImpl(this._self, this._then);

  final _ItemIndexSelected _self;
  final $Res Function(_ItemIndexSelected) _then;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? index = null,}) {
  return _then(_ItemIndexSelected(
null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _ResolutionSelected implements HelpCenterState {
  const _ResolutionSelected(this.resolution);
  

 final  WrongItemResolution resolution;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResolutionSelectedCopyWith<_ResolutionSelected> get copyWith => __$ResolutionSelectedCopyWithImpl<_ResolutionSelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResolutionSelected&&(identical(other.resolution, resolution) || other.resolution == resolution));
}


@override
int get hashCode => Object.hash(runtimeType,resolution);

@override
String toString() {
  return 'HelpCenterState.resolutionSelected(resolution: $resolution)';
}


}

/// @nodoc
abstract mixin class _$ResolutionSelectedCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
  factory _$ResolutionSelectedCopyWith(_ResolutionSelected value, $Res Function(_ResolutionSelected) _then) = __$ResolutionSelectedCopyWithImpl;
@useResult
$Res call({
 WrongItemResolution resolution
});




}
/// @nodoc
class __$ResolutionSelectedCopyWithImpl<$Res>
    implements _$ResolutionSelectedCopyWith<$Res> {
  __$ResolutionSelectedCopyWithImpl(this._self, this._then);

  final _ResolutionSelected _self;
  final $Res Function(_ResolutionSelected) _then;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? resolution = null,}) {
  return _then(_ResolutionSelected(
null == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as WrongItemResolution,
  ));
}


}

/// @nodoc


class _IssueSubmitting implements HelpCenterState {
  const _IssueSubmitting();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _IssueSubmitting);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HelpCenterState.issueSubmitting()';
}


}




/// @nodoc


class _IssueSubmitSuccess implements HelpCenterState {
  const _IssueSubmitSuccess(this.issue);
  

 final  OrderIssueModel issue;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IssueSubmitSuccessCopyWith<_IssueSubmitSuccess> get copyWith => __$IssueSubmitSuccessCopyWithImpl<_IssueSubmitSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _IssueSubmitSuccess&&(identical(other.issue, issue) || other.issue == issue));
}


@override
int get hashCode => Object.hash(runtimeType,issue);

@override
String toString() {
  return 'HelpCenterState.issueSubmitSuccess(issue: $issue)';
}


}

/// @nodoc
abstract mixin class _$IssueSubmitSuccessCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
  factory _$IssueSubmitSuccessCopyWith(_IssueSubmitSuccess value, $Res Function(_IssueSubmitSuccess) _then) = __$IssueSubmitSuccessCopyWithImpl;
@useResult
$Res call({
 OrderIssueModel issue
});




}
/// @nodoc
class __$IssueSubmitSuccessCopyWithImpl<$Res>
    implements _$IssueSubmitSuccessCopyWith<$Res> {
  __$IssueSubmitSuccessCopyWithImpl(this._self, this._then);

  final _IssueSubmitSuccess _self;
  final $Res Function(_IssueSubmitSuccess) _then;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? issue = null,}) {
  return _then(_IssueSubmitSuccess(
null == issue ? _self.issue : issue // ignore: cast_nullable_to_non_nullable
as OrderIssueModel,
  ));
}


}

/// @nodoc


class _IssueSubmitError implements HelpCenterState {
  const _IssueSubmitError({required this.message});
  

 final  String message;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IssueSubmitErrorCopyWith<_IssueSubmitError> get copyWith => __$IssueSubmitErrorCopyWithImpl<_IssueSubmitError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _IssueSubmitError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'HelpCenterState.issueSubmitError(message: $message)';
}


}

/// @nodoc
abstract mixin class _$IssueSubmitErrorCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
  factory _$IssueSubmitErrorCopyWith(_IssueSubmitError value, $Res Function(_IssueSubmitError) _then) = __$IssueSubmitErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class __$IssueSubmitErrorCopyWithImpl<$Res>
    implements _$IssueSubmitErrorCopyWith<$Res> {
  __$IssueSubmitErrorCopyWithImpl(this._self, this._then);

  final _IssueSubmitError _self;
  final $Res Function(_IssueSubmitError) _then;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_IssueSubmitError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _CancelSubmitting implements HelpCenterState {
  const _CancelSubmitting();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CancelSubmitting);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HelpCenterState.cancelSubmitting()';
}


}




/// @nodoc


class _CancelSubmitSuccess implements HelpCenterState {
  const _CancelSubmitSuccess(this.order);
  

 final  CancelledOrderModel order;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CancelSubmitSuccessCopyWith<_CancelSubmitSuccess> get copyWith => __$CancelSubmitSuccessCopyWithImpl<_CancelSubmitSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CancelSubmitSuccess&&(identical(other.order, order) || other.order == order));
}


@override
int get hashCode => Object.hash(runtimeType,order);

@override
String toString() {
  return 'HelpCenterState.cancelSubmitSuccess(order: $order)';
}


}

/// @nodoc
abstract mixin class _$CancelSubmitSuccessCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
  factory _$CancelSubmitSuccessCopyWith(_CancelSubmitSuccess value, $Res Function(_CancelSubmitSuccess) _then) = __$CancelSubmitSuccessCopyWithImpl;
@useResult
$Res call({
 CancelledOrderModel order
});




}
/// @nodoc
class __$CancelSubmitSuccessCopyWithImpl<$Res>
    implements _$CancelSubmitSuccessCopyWith<$Res> {
  __$CancelSubmitSuccessCopyWithImpl(this._self, this._then);

  final _CancelSubmitSuccess _self;
  final $Res Function(_CancelSubmitSuccess) _then;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? order = null,}) {
  return _then(_CancelSubmitSuccess(
null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as CancelledOrderModel,
  ));
}


}

/// @nodoc


class _CancelSubmitError implements HelpCenterState {
  const _CancelSubmitError({required this.message});
  

 final  String message;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CancelSubmitErrorCopyWith<_CancelSubmitError> get copyWith => __$CancelSubmitErrorCopyWithImpl<_CancelSubmitError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CancelSubmitError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'HelpCenterState.cancelSubmitError(message: $message)';
}


}

/// @nodoc
abstract mixin class _$CancelSubmitErrorCopyWith<$Res> implements $HelpCenterStateCopyWith<$Res> {
  factory _$CancelSubmitErrorCopyWith(_CancelSubmitError value, $Res Function(_CancelSubmitError) _then) = __$CancelSubmitErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class __$CancelSubmitErrorCopyWithImpl<$Res>
    implements _$CancelSubmitErrorCopyWith<$Res> {
  __$CancelSubmitErrorCopyWithImpl(this._self, this._then);

  final _CancelSubmitError _self;
  final $Res Function(_CancelSubmitError) _then;

/// Create a copy of HelpCenterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_CancelSubmitError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
