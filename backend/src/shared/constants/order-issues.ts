export type IssueType =
  | 'missing_item'
  | 'wrong_item'
  | 'damaged_item'
  | 'late_order';

export type IssueStatus =
  | 'submitted'
  | 'under_review'
  | 'resolved'
  | 'rejected';
export const TICKET = 'TKT';

export const CANCELLABLE_STATUSES = ['pending', 'preparing'] as const;
export const ACTIVE_ISSUE_STATUSES = ['submitted', 'under_review'] as const;
