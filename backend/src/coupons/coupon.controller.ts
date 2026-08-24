import type { Request, Response } from 'express';
import { couponService } from './coupon.service';
import {
  CreateCouponRequest,
  UpdateCouponRequest,
  ValidateCouponRequest,
} from './coupon.models';

type AuthedRequest<P = Record<string, string>, B = unknown> = Request<
  P,
  unknown,
  B
> & { user?: { id: string } };

class CouponController {
  private fail(res: Response, code: number, message: string) {
    return res.status(code).json({ success: false, error: message });
  }

  async listMine(req: AuthedRequest, res: Response) {
    try {
      const coupons = await couponService.listMine(req.user!.id);
      return res.status(200).json({ success: true, data: { coupons } });
    } catch (e) {
      return this.fail(res, this.status(e), this.msg(e));
    }
  }

  async create(
    req: AuthedRequest<Record<string, string>, CreateCouponRequest>,
    res: Response
  ) {
    try {
      const coupon = await couponService.create(req.user!.id, req.body);
      return res.status(201).json({ success: true, data: { coupon } });
    } catch (e) {
      return this.fail(res, this.status(e), this.msg(e));
    }
  }

  async update(
    req: AuthedRequest<{ couponId: string }, UpdateCouponRequest>,
    res: Response
  ) {
    try {
      const coupon = await couponService.update(
        req.user!.id,
        req.params.couponId,
        req.body
      );
      return res.status(200).json({ success: true, data: { coupon } });
    } catch (e) {
      return this.fail(res, this.status(e), this.msg(e));
    }
  }

  async remove(req: AuthedRequest<{ couponId: string }>, res: Response) {
    try {
      await couponService.delete(req.user!.id, req.params.couponId);
      return res.status(200).json({ success: true });
    } catch (e) {
      return this.fail(res, this.status(e), this.msg(e));
    }
  }

  async validate(
    req: AuthedRequest<Record<string, string>, ValidateCouponRequest>,
    res: Response
  ) {
    try {
      const result = await couponService.validate(
        req.body.code,
        req.body.cartTotal,
        req.body.productIds ?? [],
        req.body.cartLines ?? [],
        req.user!.id
      );
      return res.status(200).json({ success: true, data: result });
    } catch (e) {
      return this.fail(res, this.status(e), this.msg(e));
    }
  }

  private status(e: unknown): number {
    return typeof e === 'object' && e && 'statusCode' in e
      ? (e as { statusCode: number }).statusCode
      : 500;
  }

  private msg(e: unknown): string {
    return e instanceof Error ? e.message : 'Unknown error';
  }
}

export const couponController = new CouponController();
