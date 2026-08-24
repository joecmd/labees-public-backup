import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import type { Response } from 'express';
import { adminDashboardService } from '@/admins/admin-dashboard.service';
import { DashboardPeriodType } from '@/shared/constants/dashboard';

type VendorDashboardQuery = {
  period?: DashboardPeriodType;
  month?: string;
};

class VendorDashboardController {
  async getStats(
    req: AuthenticatedRequest & { query: VendorDashboardQuery },
    res: Response
  ) {
    try {
      const period = req.query.period;
      const month = req.query.month;
      const data = await adminDashboardService.getVendorDashboardStats(
        req.user!.id,
        period,
        month
      );

      res.status(200).json({ success: true, data });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getSalesChart(
    req: AuthenticatedRequest & { query: VendorDashboardQuery },
    res: Response
  ) {
    try {
      const period = req.query.period;
      const data = await adminDashboardService.getVendorDashboardSalesChart(
        req.user!.id,
        period
      );

      res.status(200).json({ success: true, data });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getProductsStats(req: AuthenticatedRequest, res: Response) {
    try {
      const data = await adminDashboardService.getVendorProductsStats(
        req.user!.id
      );
      res.status(200).json({ success: true, data });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }
}

export const vendorDashboardController = new VendorDashboardController();
