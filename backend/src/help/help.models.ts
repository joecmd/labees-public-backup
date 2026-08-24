import {
  IssuePriority,
  IssueStatus,
  IssueType,
} from '@/shared/constants/issues';

export type HelpTicketType = (typeof IssueType)[keyof typeof IssueType];
export type HelpTicketPriority =
  (typeof IssuePriority)[keyof typeof IssuePriority];
export type HelpTicketStatus = (typeof IssueStatus)[keyof typeof IssueStatus];

export type HelpTicketSource = 'web' | 'mobile' | 'phone' | 'email' | 'chat';

export type HelpContactInfoResponse = {
  email: string;
  phone: string;
  whatsapp: string;
  workingHours: string;
};

export type HelpTicketsQuery = {
  page?: number;
  limit?: number;
  status?: HelpTicketStatus;
  type?: HelpTicketType;
};

export type CreateHelpTicketRequest = {
  type: HelpTicketType;
  subject: string;
  description: string;
  relatedOrderId?: string;
  relatedProductId?: string;
  attachmentFileIds?: string[];
  tags?: string[];
  source?: HelpTicketSource;
};

export type AddHelpTicketMessageRequest = {
  message: string;
  attachmentFileIds?: string[];
};

export type HelpTicketParams = {
  ticketId: string;
};

export type HelpTicketMessageResponse = {
  id: string;
  senderType: 'customer' | 'agent' | 'system';
  message: string;
  timestamp: Date;
  attachmentUrls: string[];
};

export type HelpTicketBriefResponse = {
  id: string;
  ticketNumber: string;
  type: HelpTicketType;
  priority: HelpTicketPriority;
  status: HelpTicketStatus;
  subject: string;
  createdAt: Date;
  updatedAt: Date;
};

export type HelpTicketDetailsResponse = HelpTicketBriefResponse & {
  description: string;
  relatedOrderId?: string;
  relatedProductId?: string;
  resolution?: string;
  resolutionNotes?: string;
  expectedResolutionDate?: Date;
  actualResolutionDate?: Date;
  closedAt?: Date;
  source: HelpTicketSource;
  tags: string[];
  messages: HelpTicketMessageResponse[];
};

export type HelpTicketsListResponse = {
  tickets: HelpTicketBriefResponse[];
  pagination: {
    currentPage: number;
    totalPages: number;
    totalItems: number;
    limit: number;
  };
};
