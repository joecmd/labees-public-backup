// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'support_ticket_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SupportUserSummary _$SupportUserSummaryFromJson(Map<String, dynamic> json) =>
    SupportUserSummary(
      id: json['id'] as String,
      fullName: json['fullName'] as String?,
      email: json['email'] as String?,
    );

SupportMessageModel _$SupportMessageModelFromJson(Map<String, dynamic> json) =>
    SupportMessageModel(
      sender: SupportMessageSender.fromJson(
        json['sender'] as Map<String, dynamic>,
      ),
      message: json['message'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      attachmentUrls:
          (json['attachmentUrls'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

SupportMessageSender _$SupportMessageSenderFromJson(
  Map<String, dynamic> json,
) => SupportMessageSender(
  id: json['id'] as String,
  type: json['type'] as String,
);

SupportTicketModel _$SupportTicketModelFromJson(Map<String, dynamic> json) =>
    SupportTicketModel(
      id: json['id'] as String,
      ticketNumber: json['ticketNumber'] as String,
      type: json['type'] as String,
      priority: json['priority'] as String,
      status: json['status'] as String,
      subject: json['subject'] as String,
      customer: SupportUserSummary.fromJson(
        json['customer'] as Map<String, dynamic>,
      ),
      assignedAgent: json['assignedAgent'] == null
          ? null
          : SupportUserSummary.fromJson(
              json['assignedAgent'] as Map<String, dynamic>,
            ),
      expectedResolutionDate: json['expectedResolutionDate'] == null
          ? null
          : DateTime.parse(json['expectedResolutionDate'] as String),
      isOverdue: json['isOverdue'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      description: json['description'] as String?,
      customerPhone: json['customerPhone'] as String?,
      relatedOrderId: json['relatedOrderId'] as String?,
      resolution: json['resolution'] as String?,
      resolutionNotes: json['resolutionNotes'] as String?,
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const [],
      messages:
          (json['messages'] as List<dynamic>?)
              ?.map(
                (e) => SupportMessageModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );

SupportTicketsData _$SupportTicketsDataFromJson(Map<String, dynamic> json) =>
    SupportTicketsData(
      tickets:
          (json['tickets'] as List<dynamic>?)
              ?.map(
                (e) => SupportTicketModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );

SupportTicketsResponse _$SupportTicketsResponseFromJson(
  Map<String, dynamic> json,
) => SupportTicketsResponse(
  data: json['data'] == null
      ? null
      : SupportTicketsData.fromJson(json['data'] as Map<String, dynamic>),
);

SupportTicketData _$SupportTicketDataFromJson(Map<String, dynamic> json) =>
    SupportTicketData(
      ticket: json['ticket'] == null
          ? null
          : SupportTicketModel.fromJson(json['ticket'] as Map<String, dynamic>),
    );

SupportTicketResponse _$SupportTicketResponseFromJson(
  Map<String, dynamic> json,
) => SupportTicketResponse(
  data: json['data'] == null
      ? null
      : SupportTicketData.fromJson(json['data'] as Map<String, dynamic>),
);
