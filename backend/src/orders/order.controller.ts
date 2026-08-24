import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import { OrderStatusType } from '@/shared/constants/orders';
import type { Response } from 'express';
import { OrderMapper } from './order.mapper';
import type {
  BrandOrderParams,
  DeclineOrderRequest,
  OrderListQuery,
  OrderParams,
  OrderTrackingResponse,
  UpdateOrderStatusRequest,
} from './order.models';
import { orderService } from './order.service';

class OrderController {
  /**
   * GET /orders - List customer's orders
   */
  async listOrders(
    req: AuthenticatedRequest & { query: OrderListQuery },
    res: Response
  ) {
    try {
      const customerId = req.user!.id;
      const locale = req.locale || 'en';
      const page = Number(req.query.page) || 1;
      const limit = Number(req.query.limit) || 10;
      const status = req.query.status as OrderStatusType | undefined;

      const result = await orderService.getCustomerOrders(customerId, {
        page,
        limit,
        status,
      });

      const orders = result.orders.map(order =>
        OrderMapper.toBriefResponse(order as never, locale)
      );

      res.status(200).json({
        success: true,
        data: { orders, pagination: result.pagination },
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  /**
   * GET /orders/:orderId - Get order details
   */
  async getOrder(
    req: AuthenticatedRequest & { params: OrderParams },
    res: Response
  ) {
    try {
      const customerId = req.user!.id;
      const locale = req.locale || 'en';
      const { orderId } = req.params;

      const order = await orderService.getCustomerOrder(customerId, orderId);

      if (!order) {
        return res.status(404).json({
          success: false,
          error: 'Order not found',
        });
      }

      const response = OrderMapper.toDetailedResponse(order as never, locale);

      res.status(200).json({ success: true, data: response });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  /**
   * GET /orders/:orderId/tracking - customer-safe delivery state. Provider
   * credentials and provider order references never leave this endpoint.
   */
  async getOrderTracking(
    req: AuthenticatedRequest & { params: OrderParams },
    res: Response
  ) {
    try {
      const tracking = await orderService.getCustomerOrderTracking(
        req.user!.id,
        req.params.orderId
      );
      if (!tracking) {
        return res.status(404).json({
          success: false,
          error: 'Order not found',
        });
      }
      res.status(200).json({
        success: true,
        data: tracking as OrderTrackingResponse,
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  /**
   * GET /brands/:brandId/orders - List brand's orders
   */
  async listBrandOrders(
    req: AuthenticatedRequest & {
      params: { brandId: string };
      query: OrderListQuery;
    },
    res: Response
  ) {
    try {
      const locale = req.locale || 'en';
      const { brandId } = req.params;
      const page = Number(req.query.page) || 1;
      const limit = Number(req.query.limit) || 10;
      const status = req.query.status as OrderStatusType | undefined;

      const result = await orderService.getBrandOrders(brandId, {
        page,
        limit,
        status,
        search: req.query.search as string | undefined,
        sort: req.query.sort as string | undefined,
      });

      const orders = result.orders.map(order =>
        OrderMapper.toBrandBriefResponse(order as never, locale)
      );

      res.status(200).json({
        success: true,
        data: { orders, pagination: result.pagination },
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  /**
   * GET /brands/:brandId/orders/:orderId - Get brand order details
   */
  async getBrandOrder(
    req: AuthenticatedRequest & { params: BrandOrderParams },
    res: Response
  ) {
    try {
      const locale = req.locale || 'en';
      const { brandId, orderId } = req.params;

      const order = await orderService.getBrandOrder(brandId, orderId);

      if (!order) {
        return res.status(404).json({
          success: false,
          error: 'Order not found',
        });
      }

      const response = OrderMapper.toBrandDetailedResponse(
        order as never,
        locale
      );

      res.status(200).json({ success: true, data: response });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  /**
   * PATCH /brands/:brandId/orders/:orderId/status - Update order status
   */
  async updateOrderStatus(
    req: AuthenticatedRequest & {
      params: BrandOrderParams;
      body: UpdateOrderStatusRequest;
    },
    res: Response
  ) {
    try {
      const { brandId, orderId } = req.params;
      const { status } = req.body;

      const result = await orderService.updateOrderStatus(
        brandId,
        orderId,
        status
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
      const code = (error as { code?: string })?.code;
      res.status(statusCode).json({
        success: false,
        error: code ? { code, message: errorMessage } : errorMessage,
      });
    }
  }

  /**
   * POST /brands/:brandId/orders/:orderId/accept - Vendor accepts a pending order
   * (moves it to PREPARING).
   */
  async acceptOrder(
    req: AuthenticatedRequest & { params: BrandOrderParams },
    res: Response
  ) {
    try {
      const { brandId, orderId } = req.params;
      const result = await orderService.acceptOrder(brandId, orderId);
      res.status(200).json({
        success: true,
        message: 'Order accepted',
        data: result,
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      const code = (error as { code?: string })?.code;
      res.status(statusCode).json({
        success: false,
        error: code ? { code, message: errorMessage } : errorMessage,
      });
    }
  }

  /**
   * POST /brands/:brandId/orders/:orderId/decline - Vendor declines a pending order
   * (moves it to CANCELLED, recording the reason).
   */
  async declineOrder(
    req: AuthenticatedRequest & {
      params: BrandOrderParams;
      body: DeclineOrderRequest;
    },
    res: Response
  ) {
    try {
      const { brandId, orderId } = req.params;
      const { reason, comments } = req.body;
      const result = await orderService.declineOrder(
        brandId,
        orderId,
        reason,
        comments
      );
      res.status(200).json({
        success: true,
        message: 'Order declined',
        data: result,
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      const code = (error as { code?: string })?.code;
      res.status(statusCode).json({
        success: false,
        error: code ? { code, message: errorMessage } : errorMessage,
      });
    }
  }
}

export const orderController = new OrderController();
