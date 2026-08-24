import { CustomerIssueModel, FileModel, UserModel } from '@/entities';
import { IssueStatus } from '@/shared/constants/issues';
import { UserRoles } from '@/shared/constants/user';
import ApiError from '@/shared/errors/api-error';
import { Types } from 'mongoose';
import { AdminHelpMapper } from './admin-help.mapper';
import {
  AddHelpTicketAgentMessageRequest,
  AdminHelpTicketActionResponse,
  AdminHelpTicketDetailsResponse,
  AdminHelpTicketsListResponse,
  AdminHelpTicketsQuery,
  AssignHelpTicketAgentRequest,
  UpdateHelpTicketPriorityRequest,
  UpdateHelpTicketStatusRequest,
} from './admin-help.models';

type PopulatedTicket = {
  _id: Types.ObjectId;
  ticketNumber: string;
  customer: {
    _id: Types.ObjectId;
    fullName?: string;
    email?: string;
  };
  assignedAgent?: {
    _id: Types.ObjectId;
    fullName?: string;
    email?: string;
  };
  type: string;
  priority: string;
  status: string;
  subject: string;
  description: string;
  relatedOrder?: Types.ObjectId;
  relatedProduct?: Types.ObjectId;
  customerPhone?: string;
  expectedResolutionDate?: Date;
  actualResolutionDate?: Date;
  resolution?: string;
  resolutionNotes?: string;
  messages: Array<{
    sender: Types.ObjectId;
    senderType: 'customer' | 'agent' | 'system';
    message: string;
    timestamp: Date;
    attachments?: Types.ObjectId[];
  }>;
  wasEscalated: boolean;
  escalationReason?: string;
  escalatedTo?: Types.ObjectId;
  escalatedAt?: Date;
  tags: string[];
  createdAt: Date;
  updatedAt: Date;
  closedAt?: Date;
};

class AdminHelpService {
  private async mapAttachmentIdsToUrls(
    attachmentIds?: Types.ObjectId[]
  ): Promise<string[]> {
    if (!attachmentIds || attachmentIds.length === 0) return [];

    const files = await FileModel.find({
      _id: { $in: attachmentIds },
    }).select({ _id: 1, url: 1 });

    const fileUrlMap = new Map(
      files.map(file => [file._id.toString(), file.url])
    );

    return attachmentIds
      .map(id => fileUrlMap.get(id.toString()))
      .filter((url): url is string => !!url);
  }

  private async ensureAgentExists(agentId: string): Promise<void> {
    const agent = await UserModel.findOne({
      _id: new Types.ObjectId(agentId),
      role: {
        $in: [UserRoles.ADMIN, UserRoles.BRAND_OWNER, UserRoles.BRAND_MEMBER],
      },
    });

    if (!agent) {
      throw new ApiError('Agent not found', 404);
    }
  }

  private async getTicketOrThrow(ticketId: string): Promise<PopulatedTicket> {
    const ticket = await CustomerIssueModel.findById(ticketId)
      .populate({ path: 'customer', select: 'fullName email' })
      .populate({ path: 'assignedAgent', select: 'fullName email' })
      .lean<PopulatedTicket | null>();

    if (!ticket) {
      throw new ApiError('Help ticket not found', 404);
    }

    return ticket;
  }

  async listTickets(
    query: AdminHelpTicketsQuery
  ): Promise<AdminHelpTicketsListResponse> {
    const page = query.page || 1;
    const limit = query.limit || 20;
    const skip = (page - 1) * limit;

    const filter: Record<string, unknown> = {};

    if (query.status) filter.status = query.status;
    if (query.priority) filter.priority = query.priority;
    if (query.type) filter.type = query.type;
    if (query.customerId)
      filter.customer = new Types.ObjectId(query.customerId);
    if (query.assignedAgentId)
      filter.assignedAgent = new Types.ObjectId(query.assignedAgentId);

    if (query.unassigned) {
      filter.assignedAgent = { $exists: false };
    }

    if (query.overdue) {
      filter.expectedResolutionDate = { $lt: new Date() };
      filter.status = { $nin: [IssueStatus.RESOLVED, IssueStatus.CLOSED] };
    }

    const [tickets, totalItems] = await Promise.all([
      CustomerIssueModel.find(filter)
        .populate({ path: 'customer', select: 'fullName email' })
        .populate({ path: 'assignedAgent', select: 'fullName email' })
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit)
        .lean<PopulatedTicket[]>(),
      CustomerIssueModel.countDocuments(filter),
    ]);

    return {
      tickets: tickets.map(ticket =>
        AdminHelpMapper.toBriefResponse(ticket as never)
      ),
      pagination: {
        currentPage: page,
        totalPages: Math.ceil(totalItems / limit),
        totalItems,
        limit,
      },
    };
  }

  async getTicket(ticketId: string): Promise<AdminHelpTicketDetailsResponse> {
    const ticket = await this.getTicketOrThrow(ticketId);

    const messageAttachmentUrls = await Promise.all(
      ticket.messages.map(message =>
        this.mapAttachmentIdsToUrls(message.attachments)
      )
    );

    return AdminHelpMapper.toDetailsResponse(
      ticket as never,
      messageAttachmentUrls
    );
  }

  async assignAgent(
    ticketId: string,
    data: AssignHelpTicketAgentRequest
  ): Promise<AdminHelpTicketActionResponse> {
    if (data.agentId) {
      await this.ensureAgentExists(data.agentId);
    }

    const updateSet: Record<string, unknown> = {
      assignedAgent: data.agentId
        ? new Types.ObjectId(data.agentId)
        : undefined,
    };

    const updatedTicket = await CustomerIssueModel.findByIdAndUpdate(
      ticketId,
      {
        $set: updateSet,
      },
      {
        new: true,
      }
    )
      .populate({ path: 'customer', select: 'fullName email' })
      .populate({ path: 'assignedAgent', select: 'fullName email' })
      .lean<PopulatedTicket | null>();

    if (!updatedTicket) {
      throw new ApiError('Help ticket not found', 404);
    }

    return AdminHelpMapper.toActionResponse(updatedTicket as never);
  }

  async updatePriority(
    ticketId: string,
    data: UpdateHelpTicketPriorityRequest
  ): Promise<AdminHelpTicketActionResponse> {
    const updatedTicket = await CustomerIssueModel.findByIdAndUpdate(
      ticketId,
      {
        $set: {
          priority: data.priority,
        },
      },
      {
        new: true,
      }
    )
      .populate({ path: 'customer', select: 'fullName email' })
      .populate({ path: 'assignedAgent', select: 'fullName email' })
      .lean<PopulatedTicket | null>();

    if (!updatedTicket) {
      throw new ApiError('Help ticket not found', 404);
    }

    return AdminHelpMapper.toActionResponse(updatedTicket as never);
  }

  async updateStatus(
    ticketId: string,
    data: UpdateHelpTicketStatusRequest
  ): Promise<AdminHelpTicketActionResponse> {
    if (data.escalatedTo) {
      await this.ensureAgentExists(data.escalatedTo);
    }

    const updatePayload: Record<string, unknown> = {
      status: data.status,
    };

    if (data.resolution) updatePayload.resolution = data.resolution;
    if (data.resolutionNotes !== undefined)
      updatePayload.resolutionNotes = data.resolutionNotes;

    if (data.status === IssueStatus.ESCALATED) {
      updatePayload.wasEscalated = true;
      updatePayload.escalationReason = data.escalationReason;
      updatePayload.escalatedAt = new Date();
      updatePayload.escalatedTo = data.escalatedTo
        ? new Types.ObjectId(data.escalatedTo)
        : undefined;
    }

    if (
      data.status === IssueStatus.RESOLVED ||
      data.status === IssueStatus.CLOSED
    ) {
      updatePayload.actualResolutionDate = new Date();
      updatePayload.closedAt = new Date();
    }

    const updatedTicket = await CustomerIssueModel.findByIdAndUpdate(
      ticketId,
      {
        $set: updatePayload,
      },
      {
        new: true,
      }
    )
      .populate({ path: 'customer', select: 'fullName email' })
      .populate({ path: 'assignedAgent', select: 'fullName email' })
      .lean<PopulatedTicket | null>();

    if (!updatedTicket) {
      throw new ApiError('Help ticket not found', 404);
    }

    return AdminHelpMapper.toActionResponse(updatedTicket as never);
  }

  async addAgentMessage(
    ticketId: string,
    agentId: string,
    data: AddHelpTicketAgentMessageRequest
  ): Promise<AdminHelpTicketActionResponse> {
    const ticket = (await CustomerIssueModel.findById(ticketId)) as
      | (PopulatedTicket & {
          save: () => Promise<void>;
          messages: Array<{
            sender: Types.ObjectId;
            senderType: 'customer' | 'agent' | 'system';
            message: string;
            timestamp: Date;
            attachments?: Types.ObjectId[];
          }>;
          status: string;
        })
      | null;

    if (!ticket) {
      throw new ApiError('Help ticket not found', 404);
    }

    ticket.messages.push({
      sender: new Types.ObjectId(agentId),
      senderType: 'agent',
      message: data.message,
      timestamp: new Date(),
      attachments: (data.attachmentFileIds || []).map(
        fileId => new Types.ObjectId(fileId)
      ),
    });

    if (ticket.status === IssueStatus.OPEN) {
      ticket.status = IssueStatus.IN_PROGRESS;
    }

    await ticket.save();

    const refreshedTicket = await this.getTicketOrThrow(ticketId);
    return AdminHelpMapper.toActionResponse(refreshedTicket as never);
  }
}

export const adminHelpService = new AdminHelpService();
