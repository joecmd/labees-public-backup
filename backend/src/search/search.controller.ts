import { Request, Response } from 'express';
import { searchService } from './search.service';

class SearchController {
  /**
   * Unified search endpoint
   * GET /search?q=query&limit=10&localized=true
   */
  async search(req: Request, res: Response) {
    try {
      const query = (req.query.q as string) || '';
      const limit = parseInt(req.query.limit as string) || 10;
      const locale = req.locale || 'en';
      const localized = req.query.localized === 'true';

      const results = await searchService.search(query, {
        limit: Math.min(limit, 50), // Cap at 50 results per entity
        locale,
        localized,
      });

      res.status(200).json({
        success: true,
        data: results,
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      res.status(500).json({ success: false, error: errorMessage });
    }
  }
}

export const searchController = new SearchController();
