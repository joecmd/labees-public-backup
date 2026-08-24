import 'package:json_annotation/json_annotation.dart';

part 'support_ticket_model.g.dart';

@JsonSerializable(createToJson: false)
class SupportUserSummary {
  final String id;
  final String? fullName;
  final String? email;

  const SupportUserSummary({required this.id, this.fullName, this.email});

  factory SupportUserSummary.fromJson(Map<String, dynamic> json) =>
      _$SupportUserSummaryFromJson(json);
}

@JsonSerializable(createToJson: false)
class SupportMessageModel {
  final SupportMessageSender sender;
  final String message;
  final DateTime timestamp;
  final List<String> attachmentUrls;

  const SupportMessageModel({
    required this.sender,
    required this.message,
    required this.timestamp,
    this.attachmentUrls = const [],
  });

  factory SupportMessageModel.fromJson(Map<String, dynamic> json) =>
      _$SupportMessageModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class SupportMessageSender {
  final String id;
  final String type;

  const SupportMessageSender({required this.id, required this.type});

  factory SupportMessageSender.fromJson(Map<String, dynamic> json) =>
      _$SupportMessageSenderFromJson(json);
}

@JsonSerializable(createToJson: false)
class SupportTicketModel {
  final String id;
  final String ticketNumber;
  final String type;
  final String priority;
  final String status;
  final String subject;
  final SupportUserSummary customer;
  final SupportUserSummary? assignedAgent;
  final DateTime? expectedResolutionDate;
  final bool isOverdue;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? description;
  final String? customerPhone;
  final String? relatedOrderId;
  final String? resolution;
  final String? resolutionNotes;
  final List<String> tags;
  final List<SupportMessageModel> messages;

  const SupportTicketModel({
    required this.id,
    required this.ticketNumber,
    required this.type,
    required this.priority,
    required this.status,
    required this.subject,
    required this.customer,
    this.assignedAgent,
    this.expectedResolutionDate,
    this.isOverdue = false,
    required this.createdAt,
    required this.updatedAt,
    this.description,
    this.customerPhone,
    this.relatedOrderId,
    this.resolution,
    this.resolutionNotes,
    this.tags = const [],
    this.messages = const [],
  });

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) =>
      _$SupportTicketModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class SupportTicketsData {
  final List<SupportTicketModel> tickets;

  const SupportTicketsData({this.tickets = const []});

  factory SupportTicketsData.fromJson(Map<String, dynamic> json) =>
      _$SupportTicketsDataFromJson(json);
}

@JsonSerializable(createToJson: false)
class SupportTicketsResponse {
  final SupportTicketsData? data;

  const SupportTicketsResponse({this.data});

  factory SupportTicketsResponse.fromJson(Map<String, dynamic> json) =>
      _$SupportTicketsResponseFromJson(json);
}

@JsonSerializable(createToJson: false)
class SupportTicketData {
  final SupportTicketModel? ticket;

  const SupportTicketData({this.ticket});

  factory SupportTicketData.fromJson(Map<String, dynamic> json) =>
      _$SupportTicketDataFromJson(json);
}

@JsonSerializable(createToJson: false)
class SupportTicketResponse {
  final SupportTicketData? data;

  const SupportTicketResponse({this.data});

  factory SupportTicketResponse.fromJson(Map<String, dynamic> json) =>
      _$SupportTicketResponseFromJson(json);
}
