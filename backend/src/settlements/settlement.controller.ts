import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import { CommissionPlanType } from '@/shared/constants/commission';
import { Response } from 'express';
import { settlementService } from './settlement.service';

const fail = (res: Response, error: unknown) => {
  const status = (error as { statusCode?: number }).statusCode ?? 500;
  res.status(status).json({
    success: false,
    error: error instanceof Error ? error.message : 'Unknown error',
  });
};

export const settlementController = {
  async list(req: AuthenticatedRequest, res: Response) {
    try {
      const data = await settlementService.list(req.query.month as string);
      res.json({ success: true, data });
    } catch (error) {
      fail(res, error);
    }
  },
  async updateBank(req: AuthenticatedRequest, res: Response) {
    try {
      const data = await settlementService.updateBank(
        req.params.brandId,
        req.body
      );
      res.json({ success: true, data });
    } catch (error) {
      fail(res, error);
    }
  },
  async updateCommission(req: AuthenticatedRequest, res: Response) {
    try {
      const data = await settlementService.updateCommission(
        req.params.brandId,
        req.body.plan as CommissionPlanType,
        req.user!.id
      );
      res.json({ success: true, data });
    } catch (error) {
      fail(res, error);
    }
  },
  async markPaid(req: AuthenticatedRequest, res: Response) {
    try {
      const data = await settlementService.markPaid(
        req.params.brandId,
        req.body,
        req.user!.id
      );
      res.status(201).json({ success: true, data });
    } catch (error) {
      fail(res, error);
    }
  },
};
