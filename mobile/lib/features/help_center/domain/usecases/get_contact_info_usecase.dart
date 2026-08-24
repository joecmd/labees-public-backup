import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/help_center/data/models/contact_info_response_model.dart';
import 'package:labees/features/help_center/domain/repos/help_center_repo.dart';

class GetContactInfoUsecase {
  final HelpCenterRepo _repo;

  GetContactInfoUsecase(this._repo);

  Future<Either<ApiErrorModel, ContactInfoResponseModel>> call() =>
      _repo.getContactInfo();
}
