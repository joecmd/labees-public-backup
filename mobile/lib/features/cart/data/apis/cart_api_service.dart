import 'package:dio/dio.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:labees/features/cart/data/apis/cart_api_constants.dart';
import 'package:labees/features/cart/data/models/add_to_cart_request_model.dart';
import 'package:labees/features/cart/data/models/add_to_cart_response_model.dart';
import 'package:labees/features/cart/data/models/get_cart_response_model.dart';
import 'package:labees/features/cart/data/models/remove_cart_item_response_model.dart';
import 'package:labees/features/cart/data/models/update_cart_item_request_model.dart';
import 'package:labees/features/cart/data/models/update_cart_item_response_model.dart';
import 'package:retrofit/retrofit.dart';

part 'cart_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class CartApiService {
  factory CartApiService(Dio dio, {String baseUrl}) = _CartApiService;

  @GET(CartApiConstants.getCart)
  Future<GetCartResponseModel> getCart();

  @POST(CartApiConstants.addToCart)
  Future<AddToCartResponseModel> addToCart(
    @Body() AddToCartRequestModel request,
  );

  @PATCH(CartApiConstants.updateCartItem)
  Future<UpdateCartItemResponseModel> updateCartItem(
    @Path("itemId") String itemId,
    @Body() UpdateCartItemRequestModel request,
  );

  @DELETE(CartApiConstants.removeCartItem)
  Future<RemoveCartItemResponseModel> removeCartItem(
    @Path("itemId") String itemId,
  );
}
