import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/coupons/data/models/coupon_model.dart';
import 'package:labees_dashboard/features/coupons/data/models/coupon_request_model.dart';

part 'coupons_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class CouponsApiService {
  factory CouponsApiService(Dio dio, {String baseUrl}) = _CouponsApiService;

  @GET('/coupons/mine')
  Future<CouponsListResponse> getMine();

  @POST('/coupons')
  Future<void> createCoupon(@Body() CouponRequestModel body);

  @PUT('/coupons/{couponId}')
  Future<void> updateCoupon(
    @Path('couponId') String couponId,
    @Body() CouponRequestModel body,
  );

  @DELETE('/coupons/{couponId}')
  Future<void> deleteCoupon(@Path('couponId') String couponId);
}
