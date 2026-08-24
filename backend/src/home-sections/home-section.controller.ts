import type { Request, Response } from 'express';
import type {
  CreateHomeSectionEntryRequest,
  HomeSectionAdminListQueryRequest,
  HomeSectionEntryParamsRequest,
  ReorderHomeSectionEntriesRequest,
  ToggleHomeSectionEntryRequest,
  UpdateHomeSectionEntryRequest,
} from './home-section.models';
import {
  HomeSectionServiceError,
  homeSectionService,
} from './home-section.service';

function respondWithError(res: Response, error: unknown) {
  if (error instanceof HomeSectionServiceError) {
    return res.status(error.statusCode).json({
      success: false,
      error: error.message,
    });
  }

  const message = error instanceof Error ? error.message : 'Unknown error';
  return res.status(500).json({ success: false, error: message });
}

class HomeSectionController {
  async getActiveSections(req: Request, res: Response) {
    try {
      const result = await homeSectionService.getActiveSections(
        req.locale || 'en'
      );
      return res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      return respondWithError(res, error);
    }
  }

  async getAdminEntries(req: Request, res: Response) {
    try {
      const result = await homeSectionService.getAdminEntries(
        req.query as unknown as HomeSectionAdminListQueryRequest,
        req.locale || 'en'
      );
      return res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      return respondWithError(res, error);
    }
  }

  async getEntry(req: Request<HomeSectionEntryParamsRequest>, res: Response) {
    try {
      const entry = await homeSectionService.getEntry(
        req.params.entryId,
        req.locale || 'en'
      );
      if (!entry) {
        return res
          .status(404)
          .json({ success: false, error: 'Home section entry not found' });
      }
      return res.status(200).json({ success: true, data: { entry } });
    } catch (error: unknown) {
      return respondWithError(res, error);
    }
  }

  async createEntry(
    req: Request<object, object, CreateHomeSectionEntryRequest>,
    res: Response
  ) {
    try {
      const entry = await homeSectionService.createEntry(
        req.body,
        req.locale || 'en'
      );
      return res.status(201).json({ success: true, data: { entry } });
    } catch (error: unknown) {
      return respondWithError(res, error);
    }
  }

  async updateEntry(
    req: Request<
      HomeSectionEntryParamsRequest,
      object,
      UpdateHomeSectionEntryRequest
    >,
    res: Response
  ) {
    try {
      const entry = await homeSectionService.updateEntry(
        req.params.entryId,
        req.body,
        req.locale || 'en'
      );
      if (!entry) {
        return res
          .status(404)
          .json({ success: false, error: 'Home section entry not found' });
      }
      return res.status(200).json({ success: true, data: { entry } });
    } catch (error: unknown) {
      return respondWithError(res, error);
    }
  }

  async setEntryActive(
    req: Request<
      HomeSectionEntryParamsRequest,
      object,
      ToggleHomeSectionEntryRequest
    >,
    res: Response
  ) {
    try {
      const entry = await homeSectionService.setEntryActive(
        req.params.entryId,
        req.body.isActive,
        req.locale || 'en'
      );
      if (!entry) {
        return res
          .status(404)
          .json({ success: false, error: 'Home section entry not found' });
      }
      return res.status(200).json({ success: true, data: { entry } });
    } catch (error: unknown) {
      return respondWithError(res, error);
    }
  }

  async reorderEntries(
    req: Request<object, object, ReorderHomeSectionEntriesRequest>,
    res: Response
  ) {
    try {
      const entries = await homeSectionService.reorderEntries(
        req.body,
        req.locale || 'en'
      );
      return res.status(200).json({ success: true, data: { entries } });
    } catch (error: unknown) {
      return respondWithError(res, error);
    }
  }

  async deleteEntry(
    req: Request<HomeSectionEntryParamsRequest>,
    res: Response
  ) {
    try {
      const deleted = await homeSectionService.deleteEntry(req.params.entryId);
      if (!deleted) {
        return res
          .status(404)
          .json({ success: false, error: 'Home section entry not found' });
      }
      return res.status(200).json({
        success: true,
        message: 'Home section entry deleted successfully',
      });
    } catch (error: unknown) {
      return respondWithError(res, error);
    }
  }
}

export const homeSectionController = new HomeSectionController();
