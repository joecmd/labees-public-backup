import 'package:json_annotation/json_annotation.dart';

part 'image_upload_response_model.g.dart';

@JsonSerializable()
class ImageUploadDataModel {
  final String fileId;
  final String imageUrl;

  ImageUploadDataModel({required this.fileId, required this.imageUrl});

  factory ImageUploadDataModel.fromJson(Map<String, dynamic> json) =>
      _$ImageUploadDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$ImageUploadDataModelToJson(this);
}

@JsonSerializable()
class ImageUploadResponseModel {
  final bool success;
  final ImageUploadDataModel data;

  ImageUploadResponseModel({required this.success, required this.data});

  factory ImageUploadResponseModel.fromJson(Map<String, dynamic> json) =>
      _$ImageUploadResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$ImageUploadResponseModelToJson(this);
}
