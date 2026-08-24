import 'package:flutter_test/flutter_test.dart';
import 'package:labees/features/help_center/data/models/support_ticket_model.dart';

void main() {
  test('support ticket parses the customer and agent conversation', () {
    final ticket = SupportTicketModel.fromJson({
      'id': 'ticket-id',
      'ticketNumber': 'SUP-1001',
      'subject': 'Checkout is stuck',
      'status': 'pending_customer',
      'type': 'technical_issue',
      'messages': [
        {
          'senderType': 'customer',
          'message': 'I cannot finish checkout.',
          'timestamp': '2026-07-16T10:00:00.000Z',
        },
        {
          'senderType': 'agent',
          'message': 'Please try again now.',
          'timestamp': '2026-07-16T10:05:00.000Z',
        },
      ],
    });

    expect(ticket.id, 'ticket-id');
    expect(ticket.messages, hasLength(2));
    expect(ticket.messages.last.senderType, 'agent');
    expect(ticket.messages.last.timestamp, isNotNull);
  });
}
