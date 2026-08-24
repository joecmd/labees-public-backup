import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/core/network/models/upload_response_model.dart';
import 'package:retrofit/retrofit.dart';

part 'upload_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class UploadApiService {
  factory UploadApiService(Dio dio, {String baseUrl}) = _UploadApiService;

  // Accepts a [MultipartFile] (built from bytes) so the upload works on Flutter
  // Web, where dart:io File is unavailable. Callers use [multipartFromXFile].
  @MultiPart()
  @POST('/files/upload')
  Future<UploadResponseData> uploadImage(
    @Part(name: 'file') MultipartFile image,
  );

  @MultiPart()
  @POST('/files/upload-size-guide')
  Future<UploadResponseData> uploadSizeGuide(
    @Part(name: 'file') MultipartFile file,
  );
}
