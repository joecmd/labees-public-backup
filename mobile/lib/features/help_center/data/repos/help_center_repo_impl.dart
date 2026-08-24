import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/help_center/data/apis/help_center_api_service.dart';
import 'package:labees/features/help_center/data/models/contact_info_response_model.dart';
import 'package:labees/features/help_center/domain/repos/help_center_repo.dart';
import 'package:labees/features/help_center/data/models/support_ticket_model.dart';

class HelpCenterRepoImpl implements HelpCenterRepo {
  final HelpCenterApiService _apiService;

  HelpCenterRepoImpl(this._apiService);

  @override
  Future<Either<ApiErrorModel, ContactInfoResponseModel>>
  getContactInfo() async {
    try {
      final response = await _apiService.getContactInfo();
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, List<SupportTicketModel>>> getTickets() async {
    try {
      final response = Map<String, dynamic>.from(
        await _apiService.getTickets() as Map,
      );
      final data = response['data'] as Map<String, dynamic>? ?? const {};
      final rows = data['tickets'] as List<dynamic>? ?? const [];
      return Right(
        rows
            .whereType<Map<String, dynamic>>()
            .map(SupportTicketModel.fromJson)
            .toList(),
      );
    } catch (error) {
      return Left(ApiErrorHandler.handle(error).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, SupportTicketModel>> getTicket(String id) async {
    try {
      final response = Map<String, dynamic>.from(
        await _apiService.getTicket(id) as Map,
      );
      return Right(
        SupportTicketModel.fromJson(response['data'] as Map<String, dynamic>),
      );
    } catch (error) {
      return Left(ApiErrorHandler.handle(error).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, String>> createTicket({
    required String type,
    required String subject,
    required String description,
  }) async {
    try {
      final response = Map<String, dynamic>.from(
        await _apiService.createTicket({
              'type': type,
              'subject': subject,
              'description': description,
              'source': 'mobile',
            })
            as Map,
      );
      final data = response['data'] as Map<String, dynamic>;
      final ticket = data['ticket'] as Map<String, dynamic>;
      return Right(ticket['id'] as String);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, Unit>> addMessage(
    String id,
    String message,
  ) async {
    try {
      await _apiService.addMessage(id, {'message': message});
      return const Right(unit);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error).apiErrorModel);
    }
  }
}
