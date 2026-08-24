import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import { DashboardPeriodType } from '@/shared/constants/dashboard';
import type { Response } from 'express';
import { adminDashboardService } from './admin-dashboard.service';
import {
  AdminCustomerParamsRequest,
  AdminOrderIssuesQueryRequest,
  AdminOrderListQueryRequest,
  AdminOrderParamsRequest,
  AdminUpdateOrderStatusRequest,
  AdminAddOrderNoteRequest,
  AdminUserListQueryRequest,
  BrandOwnerParamsRequest,
  CreateAdminUserRequest,
  CreateBrandOwnerRequest,
  UpdateAdminCustomerRequest,
  AdminUserIdParamsRequest,
  UpdateAdminUserRequest,
  AdminUserSuspensionRequest,
  UpdateAdminSettingsRequest,
  UpdateBrandOwnerRequest,
} from './admin.models';
import { adminService } from './admin.service';
import { couponService } from '@/coupons/coupon.service';
import { brandService } from '@/brands/brand.service';

class AdminController {
  async createBrandOwner(
    req: AuthenticatedRequest & { body: CreateBrandOwnerRequest },
    res: Response
  ) {
    try {
      const result = await adminService.createBrandOwner(req.body);
      res.status(201).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getBrandOwner(
    req: AuthenticatedRequest & { params: BrandOwnerParamsRequest },
    res: Response
  ) {
    try {
      const brandOwner = await adminService.getBrandOwnerById(
        req.params.brandOwnerId
      );
      if (!brandOwner) {
        return res.status(404).json({
          success: false,
          error: 'Brand owner not found',
        });
      }
      res.status(200).json({ success: true, data: { brandOwner } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getAllBrandOwners(req: AuthenticatedRequest, res: Response) {
    try {
      const page = parseInt(req.query.page as string) || 1;
      const limit = parseInt(req.query.limit as string) || 10;

      const result = await adminService.getAllBrandOwners(page, limit);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getAdminUsers(
    req: AuthenticatedRequest & { query: AdminUserListQueryRequest },
    res: Response
  ) {
    try {
      const result = await adminService.getAdminUsers(req.query);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getAdminUserStats(req: AuthenticatedRequest, res: Response) {
    try {
      const result = await adminService.getAdminUserStats();
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async createAdminUser(
    req: AuthenticatedRequest & { body: CreateAdminUserRequest },
    res: Response
  ) {
    try {
      const result = await adminService.createAdminUser(req.body);
      res.status(201).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async updateBrandOwner(
    req: AuthenticatedRequest & {
      params: BrandOwnerParamsRequest;
      body: UpdateBrandOwnerRequest;
    },
    res: Response
  ) {
    try {
      const brandOwner = await adminService.updateBrandOwner(
        req.params.brandOwnerId,
        req.body,
        req.user!.id
      );
      res.status(200).json({ success: true, data: { brandOwner } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  // Toggle whether a vendor may create coupons/discounts.
  async setBrandOwnerCouponsEnabled(
    req: AuthenticatedRequest & {
      params: BrandOwnerParamsRequest;
      body: { enabled: boolean };
    },
    res: Response
  ) {
    try {
      await couponService.setCouponsEnabled(
        req.params.brandOwnerId,
        req.body.enabled
      );
      res.status(200).json({ success: true });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async deleteBrandOwner(
    req: AuthenticatedRequest & { params: BrandOwnerParamsRequest },
    res: Response
  ) {
    try {
      const deleted = await adminService.deleteBrandOwner(
        req.params.brandOwnerId
      );
      if (!deleted) {
        return res.status(404).json({
          success: false,
          error: 'Brand owner not found',
        });
      }
      res.status(200).json({
        success: true,
        message: 'Brand owner deleted successfully',
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getDashboardStats(
    req: AuthenticatedRequest & {
      query: { period?: DashboardPeriodType; month?: string };
    },
    res: Response
  ) {
    try {
      const period = req.query.period;
      const month = req.query.month;
      const result = await adminDashboardService.getAdminDashboardStats(
        period,
        month
      );
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getDashboardSalesChart(
    req: AuthenticatedRequest & { query: { period?: DashboardPeriodType } },
    res: Response
  ) {
    try {
      const period = req.query.period;
      const result =
        await adminDashboardService.getAdminDashboardSalesChart(period);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getAdminOrders(
    req: AuthenticatedRequest & { query: AdminOrderListQueryRequest },
    res: Response
  ) {
    try {
      const result = await adminDashboardService.getAdminOrders(req.query);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getAdminOrderStats(
    req: AuthenticatedRequest & { query: { period?: string } },
    res: Response
  ) {
    try {
      const result = await adminService.getAdminOrderStats(req.query.period);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getAdminOrderIssues(
    req: AuthenticatedRequest & { query: AdminOrderIssuesQueryRequest },
    res: Response
  ) {
    try {
      const result = await adminService.getAdminOrderIssues(req.query);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getAdminOrderById(
    req: AuthenticatedRequest & { params: AdminOrderParamsRequest },
    res: Response
  ) {
    try {
      const result = await adminDashboardService.getAdminOrderById(
        req.params.orderId
      );
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async updateAdminOrderStatus(
    req: AuthenticatedRequest & {
      params: AdminOrderParamsRequest;
      body: AdminUpdateOrderStatusRequest;
    },
    res: Response
  ) {
    try {
      const result = await adminDashboardService.updateAdminOrderStatus(
        req.user!.id,
        req.params.orderId,
        req.body.status
      );

      res.status(200).json({
        success: true,
        message: 'Order status updated',
        data: result,
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async addAdminOrderNote(
    req: AuthenticatedRequest & {
      params: AdminOrderParamsRequest;
      body: AdminAddOrderNoteRequest;
    },
    res: Response
  ) {
    try {
      const data = await adminDashboardService.addAdminOrderNote(
        req.user!.id,
        req.params.orderId,
        req.body.text
      );
      res.status(201).json({ success: true, data });
    } catch (error: unknown) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      const status = (error as { statusCode?: number }).statusCode ?? 500;
      res.status(status).json({ success: false, error: message });
    }
  }

  async getAdminCustomer(
    req: AuthenticatedRequest & { params: AdminCustomerParamsRequest },
    res: Response
  ) {
    try {
      const result = await adminService.getAdminCustomer(req.params);
      res.status(200).json({ success: true, data: { customer: result } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getAdminCustomerStats(
    req: AuthenticatedRequest & { params: AdminCustomerParamsRequest },
    res: Response
  ) {
    try {
      const result = await adminService.getAdminCustomerStats(req.params);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getAdminCustomerOrders(
    req: AuthenticatedRequest & {
      params: AdminCustomerParamsRequest;
      query: {
        page?: string;
        limit?: string;
        status?: string;
        search?: string;
      };
    },
    res: Response
  ) {
    try {
      const page = Number(req.query.page) || 1;
      const limit = Number(req.query.limit) || 10;
      const result = await adminService.getAdminCustomerOrders(
        req.params,
        page,
        limit,
        req.query.status,
        req.query.search
      );
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getAdminCustomerActivity(
    req: AuthenticatedRequest & { params: AdminCustomerParamsRequest },
    res: Response
  ) {
    try {
      const result = await adminService.getAdminCustomerActivity(req.params);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async updateAdminCustomer(
    req: AuthenticatedRequest & {
      params: AdminCustomerParamsRequest;
      body: UpdateAdminCustomerRequest;
    },
    res: Response
  ) {
    try {
      const result = await adminService.updateAdminCustomer(
        req.params,
        req.body,
        req.user!.id
      );
      res.status(200).json({ success: true, data: { customer: result } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getAdminUser(
    req: AuthenticatedRequest & { params: AdminUserIdParamsRequest },
    res: Response
  ) {
    try {
      const result = await adminService.getAdminUser(req.params);
      res.status(200).json({ success: true, data: { user: result } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async updateAdminUser(
    req: AuthenticatedRequest & {
      params: AdminUserIdParamsRequest;
      body: UpdateAdminUserRequest;
    },
    res: Response
  ) {
    try {
      const result = await adminService.updateAdminUser(
        req.params,
        req.body,
        req.user!.id
      );
      res.status(200).json({ success: true, data: { user: result } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async setAdminUserSuspension(
    req: AuthenticatedRequest & {
      params: AdminUserIdParamsRequest;
      body: AdminUserSuspensionRequest;
    },
    res: Response
  ) {
    try {
      const user = await adminService.setAdminUserSuspension(
        req.params,
        req.body,
        req.user!.id
      );
      res.status(200).json({ success: true, data: { user } });
    } catch (error: unknown) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      const status = (error as { statusCode?: number }).statusCode ?? 500;
      res.status(status).json({ success: false, error: message });
    }
  }

  async getAdminUserAudit(
    req: AuthenticatedRequest & { params: AdminUserIdParamsRequest },
    res: Response
  ) {
    try {
      const audit = await adminService.getAdminUserAudit(req.params);
      res.status(200).json({ success: true, data: { audit } });
    } catch (error: unknown) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      const status = (error as { statusCode?: number }).statusCode ?? 500;
      res.status(status).json({ success: false, error: message });
    }
  }

  async deleteAdminCustomer(
    req: AuthenticatedRequest & { params: AdminCustomerParamsRequest },
    res: Response
  ) {
    try {
      const deleted = await adminService.deleteAdminCustomer(req.params);
      if (!deleted) {
        return res.status(404).json({
          success: false,
          error: 'Customer not found',
        });
      }
      res.status(200).json({
        success: true,
        message: 'Customer deleted successfully',
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getBrandOwnerStats(
    req: AuthenticatedRequest & { params: BrandOwnerParamsRequest },
    res: Response
  ) {
    try {
      const result = await adminService.getBrandOwnerStats(
        req.params.brandOwnerId
      );
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getBrandOwnerRevenue(
    req: AuthenticatedRequest & {
      params: BrandOwnerParamsRequest;
      query: { period?: string };
    },
    res: Response
  ) {
    try {
      const result = await adminService.getBrandOwnerRevenue(
        req.params.brandOwnerId,
        req.query.period
      );
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  /**
   * Admin product view for a vendor.  This intentionally uses the admin
   * permission boundary instead of the public brand-products endpoint, which
   * hides brands until onboarding is complete.
   */
  async getAdminBrandProducts(
    req: AuthenticatedRequest & {
      params: { brandId: string };
      query: {
        page?: string;
        limit?: string;
        categoryId?: string;
        categorySlug?: string;
        search?: string;
        localized?: string;
      };
    },
    res: Response
  ) {
    try {
      const result = await brandService.getBrandProducts(req.params.brandId, {
        page: Number(req.query.page) || 1,
        limit: Number(req.query.limit) || 20,
        categoryId: req.query.categoryId,
        categorySlug: req.query.categorySlug,
        search: req.query.search,
        localized: req.query.localized === 'true',
        locale: req.locale || 'en',
        includeUnpublished: true,
      });
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async getSettings(req: AuthenticatedRequest, res: Response) {
    try {
      const result = await adminDashboardService.getAdminSettings();
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async updateSettings(
    req: AuthenticatedRequest & { body: UpdateAdminSettingsRequest },
    res: Response
  ) {
    try {
      const result = await adminDashboardService.updateAdminSettings(
        req.user!.id,
        req.body
      );
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async updatePaymentMethods(
    req: AuthenticatedRequest & {
      body: { methods: Array<{ type: string; enabled: boolean }> };
    },
    res: Response
  ) {
    try {
      const result = await adminDashboardService.updateAdminSettings(
        req.user!.id,
        {
          paymentMethods: req.body.methods,
        }
      );
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async updateNotificationSettings(
    req: AuthenticatedRequest & {
      body: {
        channels?: Record<string, boolean>;
        templates?: Record<string, boolean>;
      };
    },
    res: Response
  ) {
    try {
      const result = await adminDashboardService.updateAdminSettings(
        req.user!.id,
        {
          notifications: req.body,
        }
      );
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }
}

export const adminController = new AdminController();
