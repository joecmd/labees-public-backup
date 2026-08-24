import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import type { Request, Response } from 'express';
import {
  AddHelpTicketAgentMessageRequest,
  AdminHelpTicketParams,
  AdminHelpTicketsQuery,
  AssignHelpTicketAgentRequest,
  UpdateHelpTicketPriorityRequest,
  UpdateHelpTicketStatusRequest,
} from './admin-help.models';
import { adminHelpService } from './admin-help.service';

class AdminHelpController {
  private getAgentId(req: AuthenticatedRequest): string {
    return req.user!.id;
  }

  private handleError(res: Response, error: unknown) {
    const errorMessage =
      error instanceof Error ? error.message : 'Unknown error';
    const statusCode = (error as { statusCode?: number })?.statusCode || 500;

    return res.status(statusCode).json({
      success: false,
      error: errorMessage,
    });
  }

  async listTickets(
    req: Request<object, object, object, AdminHelpTicketsQuery>,
    res: Response
  ) {
    try {
      const result = await adminHelpService.listTickets({
        page: req.query.page,
        limit: req.query.limit,
        status: req.query.status,
        priority: req.query.priority,
        type: req.query.type,
        customerId: req.query.customerId,
        assignedAgentId: req.query.assignedAgentId,
        overdue: req.query.overdue,
        unassigned: req.query.unassigned,
      });

      return res.status(200).json({
        success: true,
        data: result,
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }

  async getTicket(req: Request<AdminHelpTicketParams>, res: Response) {
    try {
      const ticket = await adminHelpService.getTicket(req.params.ticketId);

      return res.status(200).json({
        success: true,
        data: { ticket },
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }

  async assignAgent(
    req: Request<AdminHelpTicketParams, object, AssignHelpTicketAgentRequest>,
    res: Response
  ) {
    try {
      const ticket = await adminHelpService.assignAgent(
        req.params.ticketId,
        req.body
      );

      return res.status(200).json({
        success: true,
        data: { ticket },
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }

  async updatePriority(
    req: Request<
      AdminHelpTicketParams,
      object,
      UpdateHelpTicketPriorityRequest
    >,
    res: Response
  ) {
    try {
      const ticket = await adminHelpService.updatePriority(
        req.params.ticketId,
        req.body
      );

      return res.status(200).json({
        success: true,
        data: { ticket },
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }

  async updateStatus(
    req: Request<AdminHelpTicketParams, object, UpdateHelpTicketStatusRequest>,
    res: Response
  ) {
    try {
      const ticket = await adminHelpService.updateStatus(
        req.params.ticketId,
        req.body
      );

      return res.status(200).json({
        success: true,
        data: { ticket },
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }

  async addMessage(
    req: Request<
      AdminHelpTicketParams,
      object,
      AddHelpTicketAgentMessageRequest
    > &
      AuthenticatedRequest,
    res: Response
  ) {
    try {
      const ticket = await adminHelpService.addAgentMessage(
        req.params.ticketId,
        this.getAgentId(req),
        req.body
      );

      return res.status(201).json({
        success: true,
        data: { ticket },
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }
}

export const adminHelpController = new AdminHelpController();
