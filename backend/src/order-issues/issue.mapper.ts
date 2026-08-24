import type { Issue } from '@/entities/issue.entity';
import type {
  IssueBreifResponse,
  IssueDetailedResponse,
  IssueResponse,
} from './issue.models';

export class OrderIssueMapper {
  static toIssueResponse(issue: Issue): IssueResponse {
    return {
      id: issue.id,
      type: issue.type,
      orderItemIndex: issue.orderItemIndex,
      notes: issue.notes,
      fileIds: issue.attachmentFileIds ?? [],
      createdAt: issue.createdAt,
    };
  }

  static toBriefResponse(issue: Issue): IssueBreifResponse {
    return {
      id: issue.id,
      ticketNumber: issue.ticketNumber,
      type: issue.type,
      status: issue.status,
      createdAt: issue.createdAt,
    };
  }

  static toDetailedResponse(
    issue: Issue,
    attachmentUrls: string[] | undefined,
    order: {
      createdAt: Date;
      priceAtPurchase?: number;
    },
    includeInternalNote = false
  ): IssueDetailedResponse {
    return {
      id: issue.id,
      ticketNumber: issue.ticketNumber,
      type: issue.type,
      status: issue.status,
      resolution: issue.resolution,
      orderItem: issue.orderItem,
      orderCreatedAt: order.createdAt,
      priceAtPurchase: order.priceAtPurchase,
      notes: issue.notes,
      attachmentUrls,
      adminNote: includeInternalNote ? issue.adminNote : undefined,
      createdAt: issue.createdAt,
      updatedAt: issue.updatedAt,
    };
  }

  static toBriefResponseArray(issues: Issue[]): IssueBreifResponse[] {
    return issues.map(issue => OrderIssueMapper.toBriefResponse(issue));
  }

  static toDetailedResponseArray(issues: Issue[]): IssueDetailedResponse[] {
    return issues.map(issue =>
      OrderIssueMapper.toDetailedResponse(
        issue,
        undefined,
        { createdAt: issue.createdAt },
        false
      )
    );
  }
}
