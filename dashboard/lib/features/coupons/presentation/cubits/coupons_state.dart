import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees_dashboard/features/coupons/data/models/coupon_model.dart';

part 'coupons_state.freezed.dart';

@freezed
sealed class CouponsState with _$CouponsState {
  const factory CouponsState.initial() = _Initial;
  const factory CouponsState.loading() = CouponsLoading;
  const factory CouponsState.success(List<CouponModel> coupons) =
      CouponsSuccess;
  const factory CouponsState.error({required String message}) = CouponsError;
  const factory CouponsState.saving() = CouponsSaving;
  const factory CouponsState.saved() = CouponsSaved;
  const factory CouponsState.saveError({required String message}) =
      CouponsSaveError;
}
