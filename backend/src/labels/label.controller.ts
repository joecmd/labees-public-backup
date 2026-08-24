import type { Request, Response } from 'express';
import { labelService } from './label.service';
import { CreateLabelRequest, UpdateLabelRequest } from './label.models';

type AuthedRequest<P = Record<string, string>, B = unknown> = Request<
  P,
  unknown,
  B
> & { user?: { id: string } };

class LabelController {
  private fail(res: Response, code: number, message: string) {
    return res.status(code).json({ success: false, error: message });
  }

  async listMine(req: AuthedRequest, res: Response) {
    try {
      const labels = await labelService.listMine(req.user!.id);
      return res.status(200).json({ success: true, data: { labels } });
    } catch (e) {
      return this.fail(res, this.status(e), this.msg(e));
    }
  }

  async create(
    req: AuthedRequest<Record<string, string>, CreateLabelRequest>,
    res: Response
  ) {
    try {
      const label = await labelService.create(req.user!.id, req.body);
      return res.status(201).json({ success: true, data: { label } });
    } catch (e) {
      return this.fail(res, this.status(e), this.msg(e));
    }
  }

  async update(
    req: AuthedRequest<{ labelId: string }, UpdateLabelRequest>,
    res: Response
  ) {
    try {
      const label = await labelService.update(
        req.user!.id,
        req.params.labelId,
        req.body
      );
      return res.status(200).json({ success: true, data: { label } });
    } catch (e) {
      return this.fail(res, this.status(e), this.msg(e));
    }
  }

  async remove(req: AuthedRequest<{ labelId: string }>, res: Response) {
    try {
      await labelService.delete(req.user!.id, req.params.labelId);
      return res.status(200).json({ success: true });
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

export const labelController = new LabelController();
