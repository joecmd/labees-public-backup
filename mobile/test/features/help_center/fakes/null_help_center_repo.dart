import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/help_center/data/models/contact_info_response_model.dart';
import 'package:labees/features/help_center/data/models/support_ticket_model.dart';
import 'package:labees/features/help_center/domain/repos/help_center_repo.dart';

class NullHelpCenterRepo implements HelpCenterRepo {
  @override
  Future<Either<ApiErrorModel, ContactInfoResponseModel>> getContactInfo() =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, Unit>> addMessage(String id, String message) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, String>> createTicket({
    required String type,
    required String subject,
    required String description,
  }) => throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, SupportTicketModel>> getTicket(String id) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, List<SupportTicketModel>>> getTickets() =>
      throw UnimplementedError();
}
