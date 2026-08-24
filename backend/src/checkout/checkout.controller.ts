import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import { OrderMapper } from '@/orders/order.mapper';
import type { Response } from 'express';
import type { CheckoutQuoteRequest, CheckoutRequest } from './checkout.models';
import { checkoutService } from './checkout.service';

class CheckoutController {
  /**
   * POST /checkout - Process checkout for a specific brand
   */
  async checkout(
    req: AuthenticatedRequest & { body: CheckoutRequest },
    res: Response
  ) {
    try {
      const customerId = req.user!.id;
      const locale = req.locale || 'en';
      const { brandId, shippingAddress, acceptPriceChanges, couponCode } =
        req.body;

      const result = await checkoutService.checkout(
        customerId,
        brandId,
        shippingAddress,
        acceptPriceChanges,
        locale,
        couponCode
      );

      const orderResponse = OrderMapper.toDetailedResponse(
        result.order as never,
        locale
      );

      res.status(201).json({
        success: true,
        message: 'Order placed successfully',
        data: {
          order: orderResponse,
          cartUpdated: result.cartUpdated,
        },
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      const code = (error as { code?: string })?.code;
      const details = (error as { details?: unknown })?.details;

      res.status(statusCode).json({
        success: false,
        error: code ? { code, message: errorMessage, details } : errorMessage,
      });
    }
  }

  async quote(
    req: AuthenticatedRequest & { body: CheckoutQuoteRequest },
    res: Response
  ) {
    try {
      const data = await checkoutService.quote(
        req.user!.id,
        req.body.brandId,
        req.body.couponCode
      );
      res.status(200).json({ success: true, data });
    } catch (error: unknown) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      const status = (error as { statusCode?: number }).statusCode ?? 500;
      res.status(status).json({ success: false, error: message });
    }
  }
}

export const checkoutController = new CheckoutController();
