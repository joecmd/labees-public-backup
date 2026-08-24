import 'package:dio/dio.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:retrofit/retrofit.dart';

import 'addresses_api_constants.dart';
import '../models/address_mutation_response_model.dart';
import '../models/all_addresses_response_model.dart';
import '../models/create_address_request_model.dart';
import '../models/update_address_request_model.dart';

part 'addresses_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class AddressesApiService {
  factory AddressesApiService(Dio dio, {String? baseUrl}) =
      _AddressesApiService;

  @GET(AddressesApiConstants.addresses)
  Future<AllAddressesResponseModel> getAllAddresses();

  @POST(AddressesApiConstants.addresses)
  Future<AddressMutationResponseModel> createAddress(
    @Body() CreateAddressRequestModel request,
  );

  @PUT(AddressesApiConstants.addressById)
  Future<AddressMutationResponseModel> updateAddress(
    @Path('addressId') String addressId,
    @Body() UpdateAddressRequestModel request,
  );

  @DELETE(AddressesApiConstants.addressById)
  Future<void> deleteAddress(@Path('addressId') String addressId);
}
