class SupportTicketModel {
  const SupportTicketModel({
    required this.id,
    required this.ticketNumber,
    required this.subject,
    required this.status,
    required this.type,
    this.description,
    this.messages = const [],
  });

  final String id;
  final String ticketNumber;
  final String subject;
  final String status;
  final String type;
  final String? description;
  final List<SupportMessageModel> messages;

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) =>
      SupportTicketModel(
        id: json['id'] as String? ?? '',
        ticketNumber: json['ticketNumber'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        status: json['status'] as String? ?? 'open',
        type: json['type'] as String? ?? 'general_inquiry',
        description: json['description'] as String?,
        messages: (json['messages'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(SupportMessageModel.fromJson)
            .toList(),
      );
}

class SupportMessageModel {
  const SupportMessageModel({
    required this.senderType,
    required this.message,
    this.timestamp,
  });

  final String senderType;
  final String message;
  final DateTime? timestamp;

  factory SupportMessageModel.fromJson(Map<String, dynamic> json) =>
      SupportMessageModel(
        senderType: json['senderType'] as String? ?? 'customer',
        message: json['message'] as String? ?? '',
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? ''),
      );
}
