import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import type { Request, Response } from 'express';
import {
  CreatePaymentIntentRequest,
  MarkPaymentFailedRequest,
  MarkPaymentPaidRequest,
  PaymentByOrderParams,
  PaymentListQuery,
  PaymentParams,
} from './payment.models';
import { paymentService } from './payment.service';

class PaymentController {
  private getUserId(req: AuthenticatedRequest): string {
    return req.user!.id;
  }

  private sendError(res: Response, error: unknown) {
    const errorMessage =
      error instanceof Error ? error.message : 'Unknown error';
    const statusCode = (error as { statusCode?: number })?.statusCode || 500;
    return res.status(statusCode).json({
      success: false,
      error: errorMessage,
    });
  }

  async listMyPayments(
    req: Request<object, object, object, PaymentListQuery> &
      AuthenticatedRequest,
    res: Response
  ) {
    try {
      const result = await paymentService.listUserPayments(
        this.getUserId(req),
        {
          page: req.query.page,
          limit: req.query.limit,
          status: req.query.status,
          method: req.query.method,
        }
      );

      return res.status(200).json({
        success: true,
        data: result,
      });
    } catch (error) {
      return this.sendError(res, error);
    }
  }

  async getMyPayment(
    req: Request<PaymentParams> & AuthenticatedRequest,
    res: Response
  ) {
    try {
      const payment = await paymentService.getUserPayment(
        this.getUserId(req),
        req.params.paymentId
      );

      return res.status(200).json({
        success: true,
        data: { payment },
      });
    } catch (error) {
      return this.sendError(res, error);
    }
  }

  async getMyPaymentByOrder(
    req: Request<PaymentByOrderParams> & AuthenticatedRequest,
    res: Response
  ) {
    try {
      const payment = await paymentService.getPaymentByOrder(
        this.getUserId(req),
        req.params.orderId
      );

      return res.status(200).json({
        success: true,
        data: { payment },
      });
    } catch (error) {
      return this.sendError(res, error);
    }
  }

  async createIntent(
    req: Request<object, object, CreatePaymentIntentRequest> &
      AuthenticatedRequest,
    res: Response
  ) {
    try {
      const paymentIntent = await paymentService.createPaymentIntent(
        this.getUserId(req),
        req.body
      );

      return res.status(201).json({
        success: true,
        data: paymentIntent,
      });
    } catch (error) {
      return this.sendError(res, error);
    }
  }

  async markPaid(
    req: Request<PaymentParams, object, MarkPaymentPaidRequest> &
      AuthenticatedRequest,
    res: Response
  ) {
    try {
      const payment = await paymentService.markPaymentPaid(
        this.getUserId(req),
        req.params.paymentId,
        req.body
      );

      return res.status(200).json({
        success: true,
        data: { payment },
      });
    } catch (error) {
      return this.sendError(res, error);
    }
  }

  async markFailed(
    req: Request<PaymentParams, object, MarkPaymentFailedRequest> &
      AuthenticatedRequest,
    res: Response
  ) {
    try {
      const payment = await paymentService.markPaymentFailed(
        this.getUserId(req),
        req.params.paymentId,
        req.body
      );

      return res.status(200).json({
        success: true,
        data: { payment },
      });
    } catch (error) {
      return this.sendError(res, error);
    }
  }
}

export const paymentController = new PaymentController();
