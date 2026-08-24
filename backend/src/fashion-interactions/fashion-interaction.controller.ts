import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import { Response } from 'express';
import { fashionInteractionService } from './fashion-interaction.service';
import { FashionInteractionRequest } from './fashion-interaction.validations';

class FashionInteractionController {
  async record(
    req: AuthenticatedRequest & { body: FashionInteractionRequest },
    res: Response
  ) {
    if (!req.user) {
      return res.status(401).json({ success: false, message: 'Unauthorized' });
    }
    const result = await fashionInteractionService.record(req.user.id, [
      req.body,
    ]);
    return res.status(202).json({ success: true, data: result });
  }

  async recordBatch(
    req: AuthenticatedRequest & {
      body: { events: FashionInteractionRequest[] };
    },
    res: Response
  ) {
    if (!req.user) {
      return res.status(401).json({ success: false, message: 'Unauthorized' });
    }
    const result = await fashionInteractionService.record(
      req.user.id,
      req.body.events
    );
    return res.status(202).json({ success: true, data: result });
  }
}

export const fashionInteractionController = new FashionInteractionController();
