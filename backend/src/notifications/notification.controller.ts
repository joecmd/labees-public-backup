import type { Request, Response } from 'express';
import {
  BroadcastNotificationRequest,
  NotificationIdParams,
  UpdateNotificationSettingsRequest,
} from './notification.models';
import { notificationService } from './notification.service';
import { NotificationCtaTargetTypeValue } from '@/entities/notification.entity';

type AuthenticatedRequest<
  P = Record<string, string>,
  ReqBody = unknown,
  ReqQuery = Record<string, string>,
> = Request<P, unknown, ReqBody, ReqQuery> & {
  user?: {
    id: string;
  };
};

class NotificationController {
  private getUserId(req: AuthenticatedRequest): string {
    return req.user!.id;
  }

  private sendError(res: Response, statusCode: number, message: string) {
    return res.status(statusCode).json({
      success: false,
      message,
    });
  }

  async listNotifications(req: AuthenticatedRequest, res: Response) {
    try {
      const result = await notificationService.listNotifications(
        this.getUserId(req)
      );

      if (!result.isSuccess) {
        return this.sendError(
          res,
          result.statusCode ?? 500,
          result.error ?? 'Failed'
        );
      }

      return res.status(200).json({
        success: true,
        data: result.getValue(),
      });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return this.sendError(res, 500, message);
    }
  }

  async getUnreadCount(req: AuthenticatedRequest, res: Response) {
    try {
      const result = await notificationService.getUnreadCount(
        this.getUserId(req)
      );

      if (!result.isSuccess) {
        return this.sendError(
          res,
          result.statusCode ?? 500,
          result.error ?? 'Failed'
        );
      }

      return res.status(200).json({
        success: true,
        data: result.getValue(),
      });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return this.sendError(res, 500, message);
    }
  }

  async markAsRead(
    req: AuthenticatedRequest<NotificationIdParams>,
    res: Response
  ) {
    try {
      const result = await notificationService.markAsRead(
        this.getUserId(req),
        req.params.notificationId
      );

      if (!result.isSuccess) {
        return this.sendError(
          res,
          result.statusCode ?? 500,
          result.error ?? 'Failed'
        );
      }

      return res.status(200).json({
        success: true,
        message: 'Notification marked as read.',
      });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return this.sendError(res, 500, message);
    }
  }

  async markAllAsRead(req: AuthenticatedRequest, res: Response) {
    try {
      const result = await notificationService.markAllAsRead(
        this.getUserId(req)
      );

      if (!result.isSuccess) {
        return this.sendError(
          res,
          result.statusCode ?? 500,
          result.error ?? 'Failed'
        );
      }

      return res.status(200).json({
        success: true,
        message: 'All notifications marked as read.',
      });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return this.sendError(res, 500, message);
    }
  }

  async getSettings(req: AuthenticatedRequest, res: Response) {
    try {
      const result = await notificationService.getSettings(this.getUserId(req));

      if (!result.isSuccess) {
        return this.sendError(
          res,
          result.statusCode ?? 500,
          result.error ?? 'Failed'
        );
      }

      return res.status(200).json({
        success: true,
        data: result.getValue(),
      });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return this.sendError(res, 500, message);
    }
  }

  async updateSettings(
    req: AuthenticatedRequest<
      Record<string, string>,
      UpdateNotificationSettingsRequest
    >,
    res: Response
  ) {
    try {
      const result = await notificationService.updateSettings(
        this.getUserId(req),
        req.body
      );

      if (!result.isSuccess) {
        return this.sendError(
          res,
          result.statusCode ?? 500,
          result.error ?? 'Failed'
        );
      }

      return res.status(200).json({
        success: true,
        data: result.getValue(),
      });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return this.sendError(res, 500, message);
    }
  }

  async registerDeviceToken(
    req: AuthenticatedRequest<Record<string, string>, { token: string }>,
    res: Response
  ) {
    try {
      await notificationService.registerDeviceToken(
        this.getUserId(req),
        req.body.token
      );
      return res.status(200).json({ success: true });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return this.sendError(res, 500, message);
    }
  }

  async unregisterDeviceToken(
    req: AuthenticatedRequest<Record<string, string>, { token: string }>,
    res: Response
  ) {
    try {
      await notificationService.unregisterDeviceToken(
        this.getUserId(req),
        req.body.token
      );
      return res.status(200).json({ success: true });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return this.sendError(res, 500, message);
    }
  }

  // Admin-only broadcast: push a marketing/announcement notification to all
  // users with device tokens, with an optional deep-link target.
  async broadcast(
    req: AuthenticatedRequest<Record<string, string>, BroadcastNotificationRequest>,
    res: Response
  ) {
    try {
      const { title, body, targetType, targetId, imageUrl } = req.body;
      const result = await notificationService.broadcastNotification({
        title,
        body,
        cta: {
          label: '',
          targetType: (targetType ?? 'none') as NotificationCtaTargetTypeValue,
          targetId,
        },
        imageUrl,
      });
      return res.status(200).json({ success: true, data: result });
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      return this.sendError(res, 500, message);
    }
  }
}

export const notificationController = new NotificationController();
