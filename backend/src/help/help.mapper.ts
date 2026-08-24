import { CustomerIssue } from '@/entities/customer-issue.entity';
import {
  HelpTicketBriefResponse,
  HelpTicketDetailsResponse,
  HelpTicketMessageResponse,
} from './help.models';

type TicketMessage = CustomerIssue['messages'][number];

type TicketDocument = CustomerIssue & {
  _id: { toString(): string };
};

export class HelpMapper {
  static toMessageResponse(
    message: TicketMessage,
    attachmentUrls: string[]
  ): HelpTicketMessageResponse {
    return {
      id: message.sender.toString(),
      senderType: message.senderType,
      message: message.message,
      timestamp: message.timestamp,
      attachmentUrls,
    };
  }

  static toBriefResponse(ticket: TicketDocument): HelpTicketBriefResponse {
    return {
      id: ticket._id.toString(),
      ticketNumber: ticket.ticketNumber,
      type: ticket.type,
      priority: ticket.priority,
      status: ticket.status,
      subject: ticket.subject,
      createdAt: ticket.createdAt,
      updatedAt: ticket.updatedAt,
    };
  }

  static toDetailsResponse(
    ticket: TicketDocument,
    messageAttachmentUrls: string[][]
  ): HelpTicketDetailsResponse {
    const messages = ticket.messages.map((message, index) =>
      this.toMessageResponse(message, messageAttachmentUrls[index] ?? [])
    );

    return {
      ...this.toBriefResponse(ticket),
      description: ticket.description,
      relatedOrderId: ticket.relatedOrder?.toString(),
      relatedProductId: ticket.relatedProduct?.toString(),
      resolution: ticket.resolution,
      resolutionNotes: ticket.resolutionNotes,
      expectedResolutionDate: ticket.expectedResolutionDate,
      actualResolutionDate: ticket.actualResolutionDate,
      closedAt: ticket.closedAt,
      source: ticket.source,
      tags: ticket.tags,
      messages,
    };
  }
}
