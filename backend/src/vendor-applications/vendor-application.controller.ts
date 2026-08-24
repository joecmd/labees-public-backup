import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import { Request, Response } from 'express';
import { vendorApplicationService } from './vendor-application.service';
import { SubmitVendorApplicationRequest } from './vendor-application.validations';

function sendError(res: Response, error: unknown) {
  const status = (error as { statusCode?: number })?.statusCode || 500;
  const message = error instanceof Error ? error.message : 'Unknown error';
  return res.status(status).json({ success: false, message });
}

class VendorApplicationController {
  async submit(
    req: Request<object, object, SubmitVendorApplicationRequest>,
    res: Response
  ) {
    try {
      const result = await vendorApplicationService.submit(req.body);
      return res.status(201).json({ success: true, data: result });
    } catch (error) {
      return sendError(res, error);
    }
  }

  async list(_req: Request, res: Response) {
    try {
      const applications = await vendorApplicationService.list();
      return res.status(200).json({ success: true, data: { applications } });
    } catch (error) {
      return sendError(res, error);
    }
  }

  async approve(req: AuthenticatedRequest, res: Response) {
    try {
      const result = await vendorApplicationService.approve(
        req.params.applicationId,
        req.user!.id
      );
      return res.status(200).json({ success: true, data: result });
    } catch (error) {
      return sendError(res, error);
    }
  }

  async reject(req: AuthenticatedRequest, res: Response) {
    try {
      const result = await vendorApplicationService.reject(
        req.params.applicationId,
        req.user!.id,
        (req.body as { reason?: string }).reason
      );
      return res.status(200).json({ success: true, data: result });
    } catch (error) {
      return sendError(res, error);
    }
  }
}

export const vendorApplicationController = new VendorApplicationController();
