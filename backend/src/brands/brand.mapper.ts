import { LocalizedContent } from '@/entities/category.entity';
import {
  BrandContact,
  BrandLocation,
  BrandSocialLink,
} from '@/entities/brand.entity';
import { Types } from 'mongoose';
import { canonicalizeMediaUrl } from '@/shared/utils/media-url';
import { BrandBriefResponse, BrandDetailedResponse } from './brand.models';

/** Populated owner type for detailed responses */
interface PopulatedOwner {
  _id: Types.ObjectId;
  fullName: string;
  email: string;
  role: string;
}

/** Brand document type for mapper input */
interface BrandDocument {
  _id: Types.ObjectId;
  name: LocalizedContent;
  description?: LocalizedContent;
  imageUrl?: string;
  logoUrl?: string;
  coverUrl?: string;
  contact?: BrandContact;
  location?: BrandLocation;
  socialLinks?: BrandSocialLink[];
  owner: Types.ObjectId | PopulatedOwner;
  commissionPlan?: string;
  commissionRate?: number;
  couponsEnabled?: boolean;
  createdAt: Date;
  updatedAt: Date;
}

export class BrandMapper {
  /**
   * Get localized content based on language preference
   */
  private static getLocalizedContent(
    content: LocalizedContent | string,
    language: string,
    localized: boolean
  ): LocalizedContent | string {
    // If input is already a string, return as is
    if (typeof content === 'string') {
      return content;
    }

    if (!localized) {
      return content; // Return full localized object
    }

    // Return localized string based on language
    const lang = language === 'ar' ? 'ar' : 'en';
    return content[lang]?.name || content.en?.name || 'Untitled';
  }
  /**
   * Transform brand entity to brief response (for lists)
   * Only includes basic brand info with owner ID
   */
  static toBriefResponse(
    brand: BrandDocument,
    locale: string = 'en',
    localized: boolean = false
  ): BrandBriefResponse {
    const owner = brand.owner;
    const ownerId =
      owner instanceof Types.ObjectId
        ? owner.toString()
        : (owner as PopulatedOwner)._id.toString();
    return {
      id: brand._id.toString(),
      name: this.getLocalizedContent(brand.name, locale, localized),
      description: brand.description
        ? this.getLocalizedContent(brand.description, locale, localized)
        : undefined,
      imageUrl: canonicalizeMediaUrl(brand.imageUrl),
      logoUrl: canonicalizeMediaUrl(brand.logoUrl),
      coverUrl: canonicalizeMediaUrl(brand.coverUrl),
      contact: brand.contact,
      location: brand.location,
      socialLinks: brand.socialLinks,
      owner: ownerId,
      commissionPlan: brand.commissionPlan as
        | BrandBriefResponse['commissionPlan']
        | undefined,
      commissionRate: brand.commissionRate,
      createdAt: brand.createdAt,
      updatedAt: brand.updatedAt,
    };
  }

  /**
   * Transform brand entity to detailed response (for single brand views)
   * Includes detailed owner information (safe, no sensitive data)
   */
  static toDetailedResponse(
    brand: BrandDocument,
    locale: string = 'en',
    localized: boolean = false
  ): BrandDetailedResponse {
    const owner = brand.owner as PopulatedOwner;
    if (
      !owner ||
      typeof owner === 'string' ||
      owner instanceof Types.ObjectId ||
      !('fullName' in owner)
    ) {
      throw new Error('Owner data must be populated for detailed response');
    }

    return {
      id: brand._id.toString(),
      name: this.getLocalizedContent(brand.name, locale, localized),
      description: brand.description
        ? this.getLocalizedContent(brand.description, locale, localized)
        : undefined,
      imageUrl: canonicalizeMediaUrl(brand.imageUrl),
      logoUrl: canonicalizeMediaUrl(brand.logoUrl),
      coverUrl: canonicalizeMediaUrl(brand.coverUrl),
      contact: brand.contact,
      location: brand.location,
      socialLinks: brand.socialLinks,
      owner: {
        id: owner._id.toString(),
        fullName: owner.fullName,
        email: owner.email,
        role: owner.role,
      },
      commissionPlan: brand.commissionPlan as
        | BrandDetailedResponse['commissionPlan']
        | undefined,
      commissionRate: brand.commissionRate,
      couponsEnabled: brand.couponsEnabled ?? false,
      createdAt: brand.createdAt,
      updatedAt: brand.updatedAt,
    };
  }

  /**
   * Transform array of brands to brief responses
   */
  static toBriefResponseArray(
    brands: BrandDocument[],
    locale: string = 'en',
    localized: boolean = false
  ): BrandBriefResponse[] {
    return brands.map(brand => this.toBriefResponse(brand, locale, localized));
  }

  /**
   * Transform array of brands to detailed responses
   */
  static toDetailedResponseArray(
    brands: BrandDocument[],
    locale: string = 'en',
    localized: boolean = false
  ): BrandDetailedResponse[] {
    return brands.map(brand =>
      this.toDetailedResponse(brand, locale, localized)
    );
  }
}
