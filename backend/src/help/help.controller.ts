import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import { Result } from '@/shared/kernal/result.type';
import type { Request, Response } from 'express';
import {
  AddHelpTicketMessageRequest,
  CreateHelpTicketRequest,
  HelpTicketParams,
  HelpTicketsQuery,
} from './help.models';
import { helpService } from './help.service';

class HelpController {
  private getUserId(req: AuthenticatedRequest): string | null {
    return req.user?.id || null;
  }

  private sendUnauthorized(res: Response) {
    return res.status(401).json({
      success: false,
      message: 'Unauthorized',
    });
  }

  private sendServiceResult<T>(
    res: Response,
    result: Result<T>,
    successStatus = 200
  ) {
    if (!result.isSuccess) {
      return res.status(result.statusCode || 400).json({
        success: false,
        message: result.error || 'Request failed',
      });
    }

    return res.status(successStatus).json({
      success: true,
      data: result.getValue(),
    });
  }

  async getContactInfo(_req: Request, res: Response) {
    try {
      const result = helpService.getContactInfo();
      return this.sendServiceResult(res, result);
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return res.status(500).json({
        success: false,
        message,
      });
    }
  }

  async listTickets(
    req: Request<object, object, object, HelpTicketsQuery> &
      AuthenticatedRequest,
    res: Response
  ) {
    try {
      const userId = this.getUserId(req);
      if (!userId) return this.sendUnauthorized(res);

      const result = await helpService.listTickets(userId, {
        page: req.query.page,
        limit: req.query.limit,
        status: req.query.status,
        type: req.query.type,
      });

      return this.sendServiceResult(res, result);
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return res.status(500).json({
        success: false,
        message,
      });
    }
  }

  async getTicket(
    req: Request<HelpTicketParams> & AuthenticatedRequest,
    res: Response
  ) {
    try {
      const userId = this.getUserId(req);
      if (!userId) return this.sendUnauthorized(res);

      const result = await helpService.getTicket(userId, req.params.ticketId);
      return this.sendServiceResult(res, result);
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return res.status(500).json({
        success: false,
        message,
      });
    }
  }

  async createTicket(
    req: Request<object, object, CreateHelpTicketRequest> &
      AuthenticatedRequest,
    res: Response
  ) {
    try {
      const userId = this.getUserId(req);
      if (!userId) return this.sendUnauthorized(res);

      const result = await helpService.createTicket(userId, req.body);
      return this.sendServiceResult(res, result, 201);
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return res.status(500).json({
        success: false,
        message,
      });
    }
  }

  async addMessage(
    req: Request<HelpTicketParams, object, AddHelpTicketMessageRequest> &
      AuthenticatedRequest,
    res: Response
  ) {
    try {
      const userId = this.getUserId(req);
      if (!userId) return this.sendUnauthorized(res);

      const result = await helpService.addMessage(
        userId,
        req.params.ticketId,
        req.body
      );

      return this.sendServiceResult(res, result, 201);
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return res.status(500).json({
        success: false,
        message,
      });
    }
  }
}

export const helpController = new HelpController();
