import type { Request, Response } from 'express';
import type { Result } from '../shared/kernal/result.type';
import type {
  CreateDamagedItemRequest,
  CreateLateOrderRequest,
  CreateMissingItemRequest,
  CreateWrongItemRequest,
  RequestOrderCancellationRequest,
} from './issue.models';
import { issueService } from './issue.service';

type AuthenticatedRequest<
  P = Record<string, string>,
  ReqBody = unknown,
  ReqQuery = Record<string, string>,
> = Request<P, unknown, ReqBody, ReqQuery> & {
  user?: { id: string; role?: string };
};

class IssueController {
  private sendResult<T>(res: Response, result: Result<T>, successStatus = 200) {
    if (!result.isSuccess) {
      const errorPayload: {
        success: false;
        message: string;
        data?: unknown;
      } = {
        success: false,
        message: result.error || 'Request failed',
      };

      if (result.details !== undefined) {
        errorPayload.data = result.details;
      }

      return res.status(result.statusCode ?? 400).json(errorPayload);
    }

    return res
      .status(successStatus)
      .json({ success: true, data: result.getValue() });
  }

  private getAuthenticatedUser(req: AuthenticatedRequest, res: Response) {
    if (!req.user) {
      res.status(401).json({ success: false, message: 'Unauthorized' });
      return null;
    }

    return req.user;
  }

  private handleUnexpectedError(
    res: Response,
    error: unknown,
    defaultStatus = 400
  ) {
    const message = error instanceof Error ? error.message : 'Unknown error';
    const statusCode =
      (error as { statusCode?: number })?.statusCode ?? defaultStatus;
    res.status(statusCode).json({ success: false, message });
  }

  async createMissingItemIssue(
    req: AuthenticatedRequest<{ orderId: string }, CreateMissingItemRequest>,
    res: Response
  ) {
    try {
      const user = this.getAuthenticatedUser(req, res);
      if (!user) return;

      const result = await issueService.createMissingItemIssue(
        user.id,
        req.params.orderId,
        req.body
      );

      return this.sendResult(res, result, 201);
    } catch (error) {
      this.handleUnexpectedError(res, error);
    }
  }

  async createWrongItemIssue(
    req: AuthenticatedRequest<{ orderId: string }, CreateWrongItemRequest>,
    res: Response
  ) {
    try {
      const user = this.getAuthenticatedUser(req, res);
      if (!user) return;

      const result = await issueService.createWrongItemIssue(
        user.id,
        req.params.orderId,
        req.body
      );

      return this.sendResult(res, result, 201);
    } catch (error) {
      this.handleUnexpectedError(res, error);
    }
  }

  async createDamagedItemIssue(
    req: AuthenticatedRequest<{ orderId: string }, CreateDamagedItemRequest>,
    res: Response
  ) {
    try {
      const user = this.getAuthenticatedUser(req, res);
      if (!user) return;

      const result = await issueService.createDamagedItemIssue(
        user.id,
        req.params.orderId,
        req.body
      );

      return this.sendResult(res, result, 201);
    } catch (error) {
      this.handleUnexpectedError(res, error);
    }
  }

  async createLateOrderIssue(
    req: AuthenticatedRequest<{ orderId: string }, CreateLateOrderRequest>,
    res: Response
  ) {
    try {
      const user = this.getAuthenticatedUser(req, res);
      if (!user) return;

      const result = await issueService.createLateOrderIssue(
        user.id,
        req.params.orderId,
        req.body
      );

      return this.sendResult(res, result, 201);
    } catch (error) {
      this.handleUnexpectedError(res, error);
    }
  }

  async listOrderIssues(
    req: AuthenticatedRequest<
      { orderId: string },
      unknown,
      { page?: string; limit?: string }
    >,
    res: Response
  ) {
    try {
      const user = this.getAuthenticatedUser(req, res);
      if (!user) return;

      const page = Number(req.query.page) || 1;
      const limit = Number(req.query.limit) || 20;
      const result = await issueService.getOrderIssues(
        user.id,
        req.params.orderId,
        page,
        limit,
        user.role
      );

      return this.sendResult(res, result);
    } catch (error) {
      this.handleUnexpectedError(res, error);
    }
  }

  async getIssue(
    req: AuthenticatedRequest<{ orderId: string; issueId: string }>,
    res: Response
  ) {
    try {
      const user = this.getAuthenticatedUser(req, res);
      if (!user) return;

      const { orderId, issueId } = req.params;
      const result = await issueService.getIssue(
        user.id,
        orderId,
        issueId,
        user.role
      );
      if (!result.isSuccess) return this.sendResult(res, result);

      return res.status(200).json({
        success: true,
        data: {
          issue: result.getValue(),
        },
      });
    } catch (error) {
      this.handleUnexpectedError(res, error, 404);
    }
  }

  async requestOrderCancellation(
    req: AuthenticatedRequest<
      { orderId: string },
      RequestOrderCancellationRequest
    >,
    res: Response
  ) {
    try {
      const user = this.getAuthenticatedUser(req, res);
      if (!user) return;

      const { reason, comments } = req.body;
      const result = await issueService.requestOrderCancellation(
        user.id,
        req.params.orderId,
        reason,
        comments
      );

      return this.sendResult(res, result);
    } catch (error) {
      this.handleUnexpectedError(res, error);
    }
  }

  async updateIssueStatus(
    req: AuthenticatedRequest<
      { orderId: string; issueId: string },
      { status: string; adminNote?: string }
    >,
    res: Response
  ) {
    try {
      const user = this.getAuthenticatedUser(req, res);
      if (!user) return;

      const { orderId, issueId } = req.params;
      const { status, adminNote } = req.body;

      const result = await issueService.updateIssueStatus(
        user.id,
        user.role ?? 'customer',
        orderId,
        issueId,
        status,
        adminNote
      );

      if (!result.isSuccess) return this.sendResult(res, result);

      return res.status(200).json({
        success: true,
        data: { issue: result.getValue() },
      });
    } catch (error) {
      this.handleUnexpectedError(res, error);
    }
  }
}

export const issueController = new IssueController();
