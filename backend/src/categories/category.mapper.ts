import { Category, LocalizedContent } from '@/entities/category.entity';
import { CategoryChildResponse, CategoryResponse } from './category.models';

export class CategoryMapper {
  /**
   * Get localized content based on language preference
   */
  private static getLocalizedContent(
    content: LocalizedContent,
    language: string,
    localized: boolean
  ): LocalizedContent | string {
    if (!localized) {
      return content; // Return full localized object
    }

    // Return localized string based on language
    const lang = language === 'ar' ? 'ar' : 'en';
    return content[lang]?.name || content.en?.name || 'Untitled';
  }

  /**
   * Transform category entity to brief response (for lists and basic references)
   */
  static toBriefResponse(category: any): {
    id: string;
    slug: string;
    content: LocalizedContent;
  } {
    return {
      id: category._id.toString(),
      slug: category.slug,
      content: category.content,
    };
  }

  /**
   * Transform category entity to detailed response
   */
  static toDetailedResponse(
    category: Category & { children?: Category[] },
    includeChildren = false,
    language = 'en',
    localized = false
  ): CategoryResponse {
    const response: CategoryResponse = {
      id: category._id!.toString(),
      slug: category.slug,
      content: this.getLocalizedContent(category.content, language, localized),
      imageUrl: category.imageUrl || null,
      parent: category.parent ? category.parent.toString() : null,
      level: category.level,
      isActive: category.isActive,
      sortOrder: category.sortOrder,
      createdAt: category.createdAt,
      updatedAt: category.updatedAt,
    };

    if (includeChildren && category.children) {
      response.children = category.children.map((child: Category) =>
        this.toChildResponse(child, language, localized)
      );
    }

    return response;
  }

  /**
   * Transform child category to response
   */
  static toChildResponse(
    category: Category,
    language = 'en',
    localized = false
  ): CategoryChildResponse {
    return {
      id: (category._id?.toString() || category.id?.toString()) as string,
      slug: category.slug,
      content: this.getLocalizedContent(category.content, language, localized),
      imageUrl: category.imageUrl || null,
      isActive: category.isActive,
      sortOrder: category.sortOrder,
      parentId: category.parent?.toString() || '',
      level: category.level,
    };
  }

  /**
   * Transform array of categories to detailed responses
   */
  static toDetailedResponseArray(
    categories: Category[],
    includeChildren = false,
    language = 'en',
    localized = false
  ): CategoryResponse[] {
    return categories.map(category =>
      this.toDetailedResponse(category, includeChildren, language, localized)
    );
  }

  /**
   * Transform category for use in product responses (brief format)
   */
  static toProductCategoryResponse(
    category: Category,
    language = 'en',
    localized = false
  ): {
    id: string;
    slug: string;
    content: LocalizedContent | string;
  } {
    return {
      id: category._id?.toString() || category.id.toString(),
      slug: category.slug,
      content: this.getLocalizedContent(category.content, language, localized),
    };
  }
}
