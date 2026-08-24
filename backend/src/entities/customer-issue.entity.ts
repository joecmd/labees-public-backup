import mongoose from 'mongoose';
import {
  IssuePriority,
  IssueResolution,
  IssueStatus,
  IssueType,
} from '../shared/constants/issues';

export type CustomerIssue = {
  id: string;
  ticketNumber: string; // Auto-generated unique ticket ID
  customer: mongoose.Types.ObjectId; // Reference to User
  assignedAgent?: mongoose.Types.ObjectId; // Reference to User (admin/support)

  // Issue Classification
  type: (typeof IssueType)[keyof typeof IssueType];
  priority: (typeof IssuePriority)[keyof typeof IssuePriority];
  status: (typeof IssueStatus)[keyof typeof IssueStatus];

  // Issue Details
  subject: string;
  description: string;

  // Related Entities (optional)
  relatedOrder?: mongoose.Types.ObjectId; // Reference to Order
  relatedProduct?: mongoose.Types.ObjectId; // Reference to Product
  relatedDriver?: mongoose.Types.ObjectId; // Reference to User (driver)

  // Customer Contact Info (at time of issue)
  customerEmail: string;
  customerPhone?: string;

  // Issue Tracking
  expectedResolutionDate?: Date;
  actualResolutionDate?: Date;
  resolution?: (typeof IssueResolution)[keyof typeof IssueResolution];
  resolutionNotes?: string;

  // Communication History
  messages: Array<{
    sender: mongoose.Types.ObjectId; // User ID
    senderType: 'customer' | 'agent' | 'system';
    message: string;
    timestamp: Date;
    attachments?: mongoose.Types.ObjectId[]; // File references
  }>;

  // Business Metrics
  customerSatisfactionRating?: number; // 1-5 scale
  wasEscalated: boolean;
  escalationReason?: string;
  escalatedTo?: mongoose.Types.ObjectId; // Senior agent/manager
  escalatedAt?: Date;

  // System Fields
  source: 'web' | 'mobile' | 'phone' | 'email' | 'chat';
  tags: string[]; // For categorization and reporting

  createdAt: Date;
  updatedAt: Date;
  closedAt?: Date;
};

const customerIssueSchema = new mongoose.Schema<CustomerIssue>(
  {
    ticketNumber: {
      type: String,
      unique: true,
      required: true,
    },
    customer: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    assignedAgent: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    },

    // Issue Classification
    type: {
      type: String,
      enum: Object.values(IssueType),
      required: true,
    },
    priority: {
      type: String,
      enum: Object.values(IssuePriority),
      default: IssuePriority.MEDIUM,
      required: true,
    },
    status: {
      type: String,
      enum: Object.values(IssueStatus),
      default: IssueStatus.OPEN,
      required: true,
    },

    // Issue Details
    subject: {
      type: String,
      required: true,
      trim: true,
      maxlength: 200,
    },
    description: {
      type: String,
      required: true,
      trim: true,
      maxlength: 2000,
    },

    // Related Entities
    relatedOrder: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Order',
    },
    relatedProduct: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Product',
    },
    relatedDriver: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    },

    // Customer Contact Info
    customerEmail: {
      type: String,
      required: true,
      lowercase: true,
    },
    customerPhone: {
      type: String,
    },

    // Issue Tracking
    expectedResolutionDate: {
      type: Date,
    },
    actualResolutionDate: {
      type: Date,
    },
    resolution: {
      type: String,
      enum: Object.values(IssueResolution),
    },
    resolutionNotes: {
      type: String,
      maxlength: 1000,
    },

    // Communication History
    messages: [
      {
        sender: {
          type: mongoose.Schema.Types.ObjectId,
          ref: 'User',
          required: true,
        },
        senderType: {
          type: String,
          enum: ['customer', 'agent', 'system'],
          required: true,
        },
        message: {
          type: String,
          required: true,
          trim: true,
        },
        timestamp: {
          type: Date,
          default: Date.now,
        },
        attachments: [
          {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'File',
          },
        ],
      },
    ],

    // Business Metrics
    customerSatisfactionRating: {
      type: Number,
      min: 1,
      max: 5,
    },
    wasEscalated: {
      type: Boolean,
      default: false,
    },
    escalationReason: {
      type: String,
    },
    escalatedTo: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    },
    escalatedAt: {
      type: Date,
    },

    // System Fields
    source: {
      type: String,
      enum: ['web', 'mobile', 'phone', 'email', 'chat'],
      default: 'web',
      required: true,
    },
    tags: {
      type: [String],
      default: [],
    },

    closedAt: {
      type: Date,
    },
  },
  {
    timestamps: true,
  }
);

// Indexes for performance
customerIssueSchema.index({ customer: 1, status: 1 });
customerIssueSchema.index({ assignedAgent: 1, status: 1 });
customerIssueSchema.index({ type: 1, priority: 1 });
customerIssueSchema.index({ relatedOrder: 1 });
customerIssueSchema.index({ ticketNumber: 1 }, { unique: true });
customerIssueSchema.index({ createdAt: -1 });
customerIssueSchema.index({ status: 1, priority: 1, createdAt: -1 });

// Auto-generate ticket number before saving
customerIssueSchema.pre('save', function (next) {
  if (!this.ticketNumber) {
    const date = new Date().toISOString().slice(2, 10).replace(/-/g, ''); // YYMMDD
    const random = Math.random().toString(36).substr(2, 6).toUpperCase(); // 6-char random
    this.ticketNumber = `TKT-${date}-${random}`;
  }

  // Set expected resolution date based on priority
  if (!this.expectedResolutionDate && this.isNew) {
    const now = new Date();
    switch (this.priority) {
      case IssuePriority.CRITICAL:
        this.expectedResolutionDate = new Date(
          now.getTime() + 2 * 60 * 60 * 1000
        ); // 2 hours
        break;
      case IssuePriority.URGENT:
        this.expectedResolutionDate = new Date(
          now.getTime() + 4 * 60 * 60 * 1000
        ); // 4 hours
        break;
      case IssuePriority.HIGH:
        this.expectedResolutionDate = new Date(
          now.getTime() + 24 * 60 * 60 * 1000
        ); // 1 day
        break;
      case IssuePriority.MEDIUM:
        this.expectedResolutionDate = new Date(
          now.getTime() + 3 * 24 * 60 * 60 * 1000
        ); // 3 days
        break;
      case IssuePriority.LOW:
        this.expectedResolutionDate = new Date(
          now.getTime() + 7 * 24 * 60 * 60 * 1000
        ); // 1 week
        break;
    }
  }

  // Set closedAt when status changes to resolved/closed
  if (
    this.isModified('status') &&
    (this.status === IssueStatus.RESOLVED || this.status === IssueStatus.CLOSED)
  ) {
    this.closedAt = new Date();
    if (!this.actualResolutionDate) {
      this.actualResolutionDate = new Date();
    }
  }

  next();
});

// Static methods for business logic
customerIssueSchema.statics.getTicketsByCustomer = function (
  customerId: string
) {
  return this.find({ customer: customerId })
    .populate('assignedAgent', 'fullName email')
    .populate('relatedOrder', 'trackingId status')
    .sort({ createdAt: -1 });
};

customerIssueSchema.statics.getOpenTicketsByAgent = function (agentId: string) {
  return this.find({
    assignedAgent: agentId,
    status: {
      $in: [
        IssueStatus.OPEN,
        IssueStatus.IN_PROGRESS,
        IssueStatus.PENDING_CUSTOMER,
      ],
    },
  })
    .populate('customer', 'fullName email phoneNumber')
    .sort({ priority: 1, createdAt: 1 }); // High priority first, then FIFO
};

customerIssueSchema.statics.getOverdueTickets = function () {
  return this.find({
    status: { $nin: [IssueStatus.RESOLVED, IssueStatus.CLOSED] },
    expectedResolutionDate: { $lt: new Date() },
  })
    .populate('customer', 'fullName email')
    .populate('assignedAgent', 'fullName email')
    .sort({ expectedResolutionDate: 1 });
};

export const CustomerIssueModel = mongoose.model<CustomerIssue>(
  'CustomerIssue',
  customerIssueSchema
);
