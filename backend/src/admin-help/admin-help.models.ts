import {
  IssuePriority,
  IssueResolution,
  IssueStatus,
  IssueType,
} from '@/shared/constants/issues';

export type AdminHelpTicketType = (typeof IssueType)[keyof typeof IssueType];
export type AdminHelpTicketPriority =
  (typeof IssuePriority)[keyof typeof IssuePriority];
export type AdminHelpTicketStatus =
  (typeof IssueStatus)[keyof typeof IssueStatus];
export type AdminHelpTicketResolution =
  (typeof IssueResolution)[keyof typeof IssueResolution];

export type AdminHelpTicketsQuery = {
  page?: number;
  limit?: number;
  status?: AdminHelpTicketStatus;
  priority?: AdminHelpTicketPriority;
  type?: AdminHelpTicketType;
  customerId?: string;
  assignedAgentId?: string;
  overdue?: boolean;
  unassigned?: boolean;
};

export type AdminHelpTicketParams = {
  ticketId: string;
};

export type AssignHelpTicketAgentRequest = {
  agentId: string | null;
};

export type UpdateHelpTicketPriorityRequest = {
  priority: AdminHelpTicketPriority;
};

export type UpdateHelpTicketStatusRequest = {
  status: AdminHelpTicketStatus;
  resolution?: AdminHelpTicketResolution;
  resolutionNotes?: string;
  escalationReason?: string;
  escalatedTo?: string;
};

export type AddHelpTicketAgentMessageRequest = {
  message: string;
  attachmentFileIds?: string[];
};

export type AdminHelpUserSummary = {
  id: string;
  fullName?: string;
  email?: string;
};

export type AdminHelpTicketMessageResponse = {
  sender: {
    id: string;
    type: 'customer' | 'agent' | 'system';
  };
  message: string;
  timestamp: Date;
  attachmentUrls: string[];
};

export type AdminHelpTicketBriefResponse = {
  id: string;
  ticketNumber: string;
  type: AdminHelpTicketType;
  priority: AdminHelpTicketPriority;
  status: AdminHelpTicketStatus;
  subject: string;
  customer: AdminHelpUserSummary;
  assignedAgent: AdminHelpUserSummary | null;
  expectedResolutionDate?: Date;
  isOverdue: boolean;
  createdAt: Date;
  updatedAt: Date;
};

export type AdminHelpTicketDetailsResponse = AdminHelpTicketBriefResponse & {
  description: string;
  relatedOrderId?: string;
  relatedProductId?: string;
  customerPhone?: string;
  resolution?: AdminHelpTicketResolution;
  resolutionNotes?: string;
  actualResolutionDate?: Date;
  closedAt?: Date;
  wasEscalated: boolean;
  escalationReason?: string;
  escalatedAt?: Date;
  escalatedTo?: string;
  tags: string[];
  messages: AdminHelpTicketMessageResponse[];
};

export type AdminHelpTicketActionResponse = {
  id: string;
  ticketNumber: string;
  status: AdminHelpTicketStatus;
  priority: AdminHelpTicketPriority;
  assignedAgentId?: string;
  updatedAt: Date;
};

export type AdminHelpTicketsListResponse = {
  tickets: AdminHelpTicketBriefResponse[];
  pagination: {
    currentPage: number;
    totalPages: number;
    totalItems: number;
    limit: number;
  };
};
