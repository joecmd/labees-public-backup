// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_upload_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ImageUploadDataModel _$ImageUploadDataModelFromJson(
  Map<String, dynamic> json,
) => ImageUploadDataModel(
  fileId: json['fileId'] as String,
  imageUrl: json['imageUrl'] as String,
);

Map<String, dynamic> _$ImageUploadDataModelToJson(
  ImageUploadDataModel instance,
) => <String, dynamic>{
  'fileId': instance.fileId,
  'imageUrl': instance.imageUrl,
};

ImageUploadResponseModel _$ImageUploadResponseModelFromJson(
  Map<String, dynamic> json,
) => ImageUploadResponseModel(
  success: json['success'] as bool,
  data: ImageUploadDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ImageUploadResponseModelToJson(
  ImageUploadResponseModel instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
