import { Request, Response } from 'express';
import { geocodingService } from './geocoding.service';

class GeocodingController {
  /** GET /geocoding/search?q=&limit= → autocomplete results. */
  async search(req: Request, res: Response) {
    try {
      const query = (req.query.q as string) || '';
      const limit = parseInt(req.query.limit as string) || 5;
      const results = await geocodingService.search(query, limit);
      res.status(200).json({ success: true, data: results });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      res.status(500).json({ success: false, error: errorMessage });
    }
  }

  /** GET /geocoding/reverse?lat=&lng= → readable formatted address. */
  async reverse(req: Request, res: Response) {
    try {
      const lat = parseFloat(req.query.lat as string);
      const lng = parseFloat(req.query.lng as string);
      if (Number.isNaN(lat) || Number.isNaN(lng)) {
        res
          .status(400)
          .json({ success: false, error: 'lat and lng are required numbers' });
        return;
      }
      const result = await geocodingService.reverse(lat, lng);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      res.status(500).json({ success: false, error: errorMessage });
    }
  }
}

export const geocodingController = new GeocodingController();
