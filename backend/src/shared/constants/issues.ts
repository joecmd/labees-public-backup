export const IssueType = {
  ORDER_RELATED: 'order_related',
  DELIVERY_ISSUE: 'delivery_issue',
  PRODUCT_QUALITY: 'product_quality',
  PAYMENT_ISSUE: 'payment_issue',
  ACCOUNT_ISSUE: 'account_issue',
  DRIVER_COMPLAINT: 'driver_complaint',
  REFUND_REQUEST: 'refund_request',
  TECHNICAL_ISSUE: 'technical_issue',
  GENERAL_INQUIRY: 'general_inquiry',
  OTHER: 'other',
} as const;

export const IssuePriority = {
  LOW: 'low',
  MEDIUM: 'medium',
  HIGH: 'high',
  URGENT: 'urgent',
  CRITICAL: 'critical',
} as const;

export const IssueStatus = {
  OPEN: 'open',
  IN_PROGRESS: 'in_progress',
  PENDING_CUSTOMER: 'pending_customer',
  RESOLVED: 'resolved',
  CLOSED: 'closed',
  ESCALATED: 'escalated',
  REOPENED: 'reopened',
} as const;

export const IssueResolution = {
  RESOLVED_SUCCESSFULLY: 'resolved_successfully',
  REFUND_ISSUED: 'refund_issued',
  REPLACEMENT_SENT: 'replacement_sent',
  CUSTOMER_EDUCATED: 'customer_educated',
  POLICY_CLARIFIED: 'policy_clarified',
  TECHNICAL_FIX_APPLIED: 'technical_fix_applied',
  ESCALATED_TO_MANAGEMENT: 'escalated_to_management',
  NO_ACTION_REQUIRED: 'no_action_required',
  DUPLICATE_ISSUE: 'duplicate_issue',
  INVALID_COMPLAINT: 'invalid_complaint',
} as const;
