import {
  CustomerIssueModel,
  FileModel,
  OrderModel,
  ProductModel,
  UserModel,
} from '@/entities';
import { IssuePriority, IssueStatus } from '@/shared/constants/issues';
import { Result } from '@/shared/kernal/result.type';
import { Types } from 'mongoose';
import { HelpMapper } from './help.mapper';
import {
  AddHelpTicketMessageRequest,
  HelpContactInfoResponse,
  CreateHelpTicketRequest,
  HelpTicketDetailsResponse,
  HelpTicketsListResponse,
  HelpTicketsQuery,
} from './help.models';

type TicketDocument = {
  _id: Types.ObjectId;
  ticketNumber: string;
  customer: Types.ObjectId;
  assignedAgent?: Types.ObjectId;
  type: string;
  priority: string;
  status: string;
  subject: string;
  description: string;
  relatedOrder?: Types.ObjectId;
  relatedProduct?: Types.ObjectId;
  customerEmail: string;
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
  source: 'web' | 'mobile' | 'phone' | 'email' | 'chat';
  tags: string[];
  createdAt: Date;
  updatedAt: Date;
  closedAt?: Date;
};

type UserProjection = {
  _id: Types.ObjectId;
  email: string;
  phoneNumber?: string;
};

class HelpService {
  getContactInfo(): Result<HelpContactInfoResponse> {
    return Result.ok({
      email: process.env.HELP_CONTACT_EMAIL || 'support@labees.com',
      phone: process.env.HELP_CONTACT_PHONE || '+201000000000',
      whatsapp: process.env.HELP_CONTACT_WHATSAPP || '+201000000000',
      workingHours:
        process.env.HELP_CONTACT_WORKING_HOURS || 'Sun-Thu 9:00 AM - 6:00 PM',
    });
  }

  private async validateAttachmentOwnership(
    userId: string,
    attachmentFileIds?: string[]
  ): Promise<Result<null>> {
    if (!attachmentFileIds || attachmentFileIds.length === 0) {
      return Result.ok(null);
    }

    const uniqueFileIds = [...new Set(attachmentFileIds)];
    const files = await FileModel.find({
      _id: { $in: uniqueFileIds },
      owner: userId,
    }).select({ _id: 1 });

    if (files.length !== uniqueFileIds.length) {
      return Result.fail(
        'One or more attachment file IDs are invalid or do not belong to you.',
        422
      );
    }

    return Result.ok(null);
  }

  private async ensureOrderOwnership(
    userId: string,
    relatedOrderId?: string
  ): Promise<Result<null>> {
    if (!relatedOrderId) return Result.ok(null);

    const orderExists = await OrderModel.exists({
      _id: relatedOrderId,
      customer: userId,
    });

    if (!orderExists) {
      return Result.fail('Related order not found for this user.', 422);
    }

    return Result.ok(null);
  }

  private async ensureProductExists(
    relatedProductId?: string
  ): Promise<Result<null>> {
    if (!relatedProductId) return Result.ok(null);

    const productExists = await ProductModel.exists({ _id: relatedProductId });
    if (!productExists) {
      return Result.fail('Related product not found.', 422);
    }

    return Result.ok(null);
  }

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

  async listTickets(
    userId: string,
    query: HelpTicketsQuery
  ): Promise<Result<HelpTicketsListResponse>> {
    try {
      const page = query.page || 1;
      const limit = query.limit || 20;
      const skip = (page - 1) * limit;

      const filter: Record<string, unknown> = {
        customer: new Types.ObjectId(userId),
      };

      if (query.status) filter.status = query.status;
      if (query.type) filter.type = query.type;

      const [tickets, totalItems] = await Promise.all([
        CustomerIssueModel.find(filter)
          .sort({ createdAt: -1 })
          .skip(skip)
          .limit(limit)
          .lean<TicketDocument[]>(),
        CustomerIssueModel.countDocuments(filter),
      ]);

      return Result.ok({
        tickets: tickets.map(ticket =>
          HelpMapper.toBriefResponse(ticket as never)
        ),
        pagination: {
          currentPage: page,
          totalPages: Math.ceil(totalItems / limit),
          totalItems,
          limit,
        },
      });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return Result.fail(message, 500);
    }
  }

  async getTicket(
    userId: string,
    ticketId: string
  ): Promise<Result<HelpTicketDetailsResponse>> {
    try {
      const ticket = await CustomerIssueModel.findOne({
        _id: ticketId,
        customer: new Types.ObjectId(userId),
      }).lean<TicketDocument | null>();

      if (!ticket) {
        return Result.fail('Help ticket not found.', 404);
      }

      const messageAttachmentUrls = await Promise.all(
        ticket.messages.map(message =>
          this.mapAttachmentIdsToUrls(message.attachments)
        )
      );

      return Result.ok(
        HelpMapper.toDetailsResponse(ticket as never, messageAttachmentUrls)
      );
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return Result.fail(message, 500);
    }
  }

  async createTicket(
    userId: string,
    data: CreateHelpTicketRequest
  ): Promise<Result<{ ticket: { id: string; ticketNumber: string } }>> {
    try {
      const user = await UserModel.findById(userId)
        .select({ _id: 1, email: 1, phoneNumber: 1 })
        .lean<UserProjection | null>();

      if (!user) {
        return Result.fail('User not found.', 404);
      }

      const orderValidation = await this.ensureOrderOwnership(
        userId,
        data.relatedOrderId
      );
      if (!orderValidation.isSuccess) {
        return Result.fail(orderValidation.error || 'Invalid order', 422);
      }

      const productValidation = await this.ensureProductExists(
        data.relatedProductId
      );
      if (!productValidation.isSuccess) {
        return Result.fail(productValidation.error || 'Invalid product', 422);
      }

      const attachmentValidation = await this.validateAttachmentOwnership(
        userId,
        data.attachmentFileIds
      );
      if (!attachmentValidation.isSuccess) {
        return Result.fail(
          attachmentValidation.error || 'Invalid attachments',
          attachmentValidation.statusCode || 422
        );
      }

      const normalizedTags = (data.tags || [])
        .map(tag => tag.trim())
        .filter(tag => tag.length > 0)
        .map(tag => tag.toLowerCase());

      const initialMessage = {
        sender: new Types.ObjectId(userId),
        senderType: 'customer' as const,
        message: data.description,
        timestamp: new Date(),
        attachments: (data.attachmentFileIds || []).map(
          fileId => new Types.ObjectId(fileId)
        ),
      };

      const createdTicket = await CustomerIssueModel.create({
        customer: new Types.ObjectId(userId),
        type: data.type,
        priority: IssuePriority.MEDIUM,
        status: IssueStatus.OPEN,
        subject: data.subject,
        description: data.description,
        relatedOrder: data.relatedOrderId
          ? new Types.ObjectId(data.relatedOrderId)
          : undefined,
        relatedProduct: data.relatedProductId
          ? new Types.ObjectId(data.relatedProductId)
          : undefined,
        customerEmail: user.email,
        customerPhone: user.phoneNumber,
        messages: [initialMessage],
        source: data.source || 'mobile',
        tags: normalizedTags,
      });

      return Result.ok({
        ticket: {
          id: createdTicket._id.toString(),
          ticketNumber: createdTicket.ticketNumber,
        },
      });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return Result.fail(`Failed to create help ticket: ${message}`, 500);
    }
  }

  async addMessage(
    userId: string,
    ticketId: string,
    data: AddHelpTicketMessageRequest
  ): Promise<Result<{ message: string }>> {
    try {
      const ticket = await CustomerIssueModel.findOne({
        _id: ticketId,
        customer: new Types.ObjectId(userId),
      });

      if (!ticket) {
        return Result.fail('Help ticket not found.', 404);
      }

      if (
        ticket.status === IssueStatus.CLOSED ||
        ticket.status === IssueStatus.RESOLVED
      ) {
        return Result.fail(
          'Cannot add messages to a closed or resolved ticket.',
          422
        );
      }

      const attachmentValidation = await this.validateAttachmentOwnership(
        userId,
        data.attachmentFileIds
      );
      if (!attachmentValidation.isSuccess) {
        return Result.fail(
          attachmentValidation.error || 'Invalid attachments',
          attachmentValidation.statusCode || 422
        );
      }

      ticket.messages.push({
        sender: new Types.ObjectId(userId),
        senderType: 'customer',
        message: data.message,
        timestamp: new Date(),
        attachments: (data.attachmentFileIds || []).map(
          fileId => new Types.ObjectId(fileId)
        ),
      });

      if (ticket.status === IssueStatus.PENDING_CUSTOMER) {
        ticket.status = IssueStatus.REOPENED;
      }

      await ticket.save();

      return Result.ok({
        message: 'Message added successfully.',
      });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return Result.fail(`Failed to add message: ${message}`, 500);
    }
  }
}

export const helpService = new HelpService();
