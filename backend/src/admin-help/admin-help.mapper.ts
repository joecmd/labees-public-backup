import { CustomerIssue } from '@/entities/customer-issue.entity';
import {
  AdminHelpTicketActionResponse,
  AdminHelpTicketBriefResponse,
  AdminHelpTicketDetailsResponse,
} from './admin-help.models';

type PopulatedUser = {
  _id: { toString(): string };
  fullName?: string;
  email?: string;
};

type PopulatedTicket = CustomerIssue & {
  _id: { toString(): string };
  customer: PopulatedUser | { toString(): string };
  assignedAgent?: PopulatedUser | { toString(): string };
};

export class AdminHelpMapper {
  private static toUserSummary(user: PopulatedUser | { toString(): string }) {
    if ('_id' in user) {
      return {
        id: user._id.toString(),
        fullName: user.fullName,
        email: user.email,
      };
    }

    return {
      id: user.toString(),
    };
  }

  static toBriefResponse(
    ticket: PopulatedTicket
  ): AdminHelpTicketBriefResponse {
    const now = new Date();
    const isOverdue =
      !!ticket.expectedResolutionDate &&
      ticket.expectedResolutionDate < now &&
      ticket.status !== 'resolved' &&
      ticket.status !== 'closed';

    return {
      id: ticket._id.toString(),
      ticketNumber: ticket.ticketNumber,
      type: ticket.type,
      priority: ticket.priority,
      status: ticket.status,
      subject: ticket.subject,
      customer: this.toUserSummary(ticket.customer),
      assignedAgent: ticket.assignedAgent
        ? this.toUserSummary(ticket.assignedAgent)
        : null,
      expectedResolutionDate: ticket.expectedResolutionDate,
      isOverdue,
      createdAt: ticket.createdAt,
      updatedAt: ticket.updatedAt,
    };
  }

  static toDetailsResponse(
    ticket: PopulatedTicket,
    messageAttachmentUrls: string[][]
  ): AdminHelpTicketDetailsResponse {
    return {
      ...this.toBriefResponse(ticket),
      description: ticket.description,
      relatedOrderId: ticket.relatedOrder?.toString(),
      relatedProductId: ticket.relatedProduct?.toString(),
      customerPhone: ticket.customerPhone,
      resolution: ticket.resolution,
      resolutionNotes: ticket.resolutionNotes,
      actualResolutionDate: ticket.actualResolutionDate,
      closedAt: ticket.closedAt,
      wasEscalated: ticket.wasEscalated,
      escalationReason: ticket.escalationReason,
      escalatedAt: ticket.escalatedAt,
      escalatedTo: ticket.escalatedTo?.toString(),
      tags: ticket.tags,
      messages: ticket.messages.map((message, index) => ({
        sender: {
          id: message.sender.toString(),
          type: message.senderType,
        },
        message: message.message,
        timestamp: message.timestamp,
        attachmentUrls: messageAttachmentUrls[index] ?? [],
      })),
    };
  }

  static toActionResponse(
    ticket: PopulatedTicket
  ): AdminHelpTicketActionResponse {
    return {
      id: ticket._id.toString(),
      ticketNumber: ticket.ticketNumber,
      status: ticket.status,
      priority: ticket.priority,
      assignedAgentId: ticket.assignedAgent
        ? this.toUserSummary(ticket.assignedAgent).id
        : undefined,
      updatedAt: ticket.updatedAt,
    };
  }
}
