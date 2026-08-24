import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import { Request, Response } from 'express';
import {
  ClaimVendorInvitationRequest,
  CreateVendorInvitationRequest,
} from './vendor-invitation.validations';
import { vendorInvitationService } from './vendor-invitation.service';

function sendError(res: Response, error: unknown) {
  const statusCode = (error as { statusCode?: number })?.statusCode || 500;
  const message = error instanceof Error ? error.message : 'Unknown error';
  return res.status(statusCode).json({ success: false, message });
}

class VendorInvitationController {
  async list(_req: Request, res: Response) {
    try {
      const result = await vendorInvitationService.list();
      return res
        .status(200)
        .json({ success: true, data: { invitations: result } });
    } catch (error) {
      return sendError(res, error);
    }
  }

  async create(
    req: Request<object, object, CreateVendorInvitationRequest> &
      AuthenticatedRequest,
    res: Response
  ) {
    try {
      if (!req.user?.id) {
        return res
          .status(401)
          .json({ success: false, message: 'Unauthorized' });
      }
      const result = await vendorInvitationService.create(
        req.body,
        req.user.id
      );
      return res.status(201).json({ success: true, data: result });
    } catch (error) {
      return sendError(res, error);
    }
  }

  async getPublic(req: Request, res: Response) {
    try {
      const result = await vendorInvitationService.getPublic(req.params.token);
      return res.status(200).json({ success: true, data: result });
    } catch (error) {
      return sendError(res, error);
    }
  }

  async revoke(req: Request<{ invitationId: string }>, res: Response) {
    try {
      const result = await vendorInvitationService.revoke(
        req.params.invitationId
      );
      return res.status(200).json({ success: true, data: result });
    } catch (error) {
      return sendError(res, error);
    }
  }

  async claim(
    req: Request<{ token: string }, object, ClaimVendorInvitationRequest>,
    res: Response
  ) {
    try {
      const result = await vendorInvitationService.claim(
        req.params.token,
        req.body
      );
      return res.status(201).json({ success: true, data: result });
    } catch (error) {
      return sendError(res, error);
    }
  }
}

export const vendorInvitationController = new VendorInvitationController();
