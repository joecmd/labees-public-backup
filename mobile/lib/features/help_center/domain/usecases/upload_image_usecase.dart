import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/help_center/data/models/image_upload_response_model.dart';
import 'package:labees/features/help_center/domain/repos/order_issues_repo.dart';

class UploadImageUsecase {
  final OrderIssuesRepo _repo;

  UploadImageUsecase(this._repo);

  Future<Either<ApiErrorModel, ImageUploadResponseModel>> call(File imageFile) =>
      _repo.uploadImage(imageFile);
}
