import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/coupons/data/apis/coupons_api_service.dart';
import 'package:labees_dashboard/features/coupons/data/models/coupon_model.dart';
import 'package:labees_dashboard/features/coupons/data/models/coupon_request_model.dart';

// Domain layer omitted: pure pass-through
class CouponsRepoImpl {
  final CouponsApiService _apiService;

  CouponsRepoImpl(this._apiService);

  Future<Either<ApiErrorHandler, List<CouponModel>>> fetchCoupons() async {
    try {
      final response = await _apiService.getMine();
      return Right(response.data?.coupons ?? []);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> createCoupon(
    CouponRequestModel body,
  ) async {
    try {
      await _apiService.createCoupon(body);
      return const Right(unit);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> updateCoupon(
    String id,
    CouponRequestModel body,
  ) async {
    try {
      await _apiService.updateCoupon(id, body);
      return const Right(unit);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> deleteCoupon(String id) async {
    try {
      await _apiService.deleteCoupon(id);
      return const Right(unit);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
