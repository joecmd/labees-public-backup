import { NextFunction, Request, Response } from 'express';
import {
  CreateCategoryRequest,
  UpdateCategoryRequest,
} from './category.models';
import { categoryService } from './category.service';

class CategoryController {
  async createCategory(req: Request, res: Response, next: NextFunction) {
    try {
      const data: CreateCategoryRequest = req.body;
      const result = await categoryService.createCategory(data);

      res.status(201).json({
        success: true,
        message: req.t('messages.created', {
          entity: req.t('entities.category'),
        }),
        data: result,
      });
    } catch (error) {
      next(error);
    }
  }

  async getAllCategories(req: Request, res: Response, next: NextFunction) {
    try {
      const {
        page = 1,
        limit = 10,
        level,
        parentId,
        localized,
        separated,
      } = req.query;
      const language = req.language || 'en'; // Get language from localization middleware
      const isLocalized = localized === 'true';

      // If separated=true, return categories separated into main and sub categories without pagination
      if (separated === 'true') {
        const result = await categoryService.getCategoriesSeparated(
          language,
          isLocalized
        );

        return res.status(200).json({
          success: true,
          message: req.t('messages.operationCompleted'),
          data: result,
        });
      }

      // Default paginated response
      const result = await categoryService.getAllCategories(
        Number(page),
        Number(limit),
        level ? Number(level) : undefined,
        parentId as string,
        language,
        isLocalized
      );

      res.status(200).json({
        success: true,
        message: req.t('messages.operationCompleted'),
        data: result,
      });
    } catch (error) {
      next(error);
    }
  }

  async getCategoryById(req: Request, res: Response, next: NextFunction) {
    try {
      const { categoryId } = req.params;
      const { localized } = req.query;
      const language = req.language || 'en'; // Get language from localization middleware
      const isLocalized = localized === 'true';

      const result = await categoryService.getCategoryById(
        categoryId,
        language,
        isLocalized
      );

      if (!result) {
        return res.status(404).json({
          success: false,
          message: req.t('messages.notFound', {
            entity: req.t('entities.category'),
          }),
        });
      }

      res.status(200).json({
        success: true,
        message: req.t('messages.operationCompleted'),
        data: { category: result },
      });
    } catch (error) {
      next(error);
    }
  }

  async getCategoryBySlug(req: Request, res: Response, next: NextFunction) {
    try {
      const { slug } = req.params;
      const { localized } = req.query;
      const language = req.language || 'en'; // Get language from localization middleware
      const isLocalized = localized === 'true';

      const result = await categoryService.getCategoryBySlug(
        slug,
        language,
        isLocalized
      );

      if (!result) {
        return res.status(404).json({
          success: false,
          message: req.t('messages.notFound', {
            entity: req.t('entities.category'),
          }),
        });
      }

      res.status(200).json({
        success: true,
        message: req.t('messages.operationCompleted'),
        data: { category: result },
      });
    } catch (error) {
      next(error);
    }
  }

  async updateCategory(req: Request, res: Response, next: NextFunction) {
    try {
      const { categoryId } = req.params;
      const data: UpdateCategoryRequest = req.body;
      const result = await categoryService.updateCategory(categoryId, data);

      res.status(200).json({
        success: true,
        message: req.t('messages.updated', {
          entity: req.t('entities.category'),
        }),
        data: { category: result },
      });
    } catch (error) {
      next(error);
    }
  }

  async deleteCategory(req: Request, res: Response, next: NextFunction) {
    try {
      const { categoryId } = req.params;
      await categoryService.deleteCategory(categoryId);

      res.status(200).json({
        success: true,
        message: req.t('messages.deleted', {
          entity: req.t('entities.category'),
        }),
      });
    } catch (error) {
      next(error);
    }
  }
}

export const categoryController = new CategoryController();
