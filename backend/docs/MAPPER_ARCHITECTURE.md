# Data Transformation Architecture - Mappers

This document explains the standardized data transformation architecture implemented using dedicated mapper classes following industry best practices.

## Architecture Overview

### Before (❌ Problematic)
- Data transformation logic was mixed within service classes
- Inconsistent transformation patterns across different modules
- Violation of Single Responsibility Principle
- Difficult to maintain and test transformation logic
- Raw MongoDB models were sometimes exposed

### After (✅ Improved)
- Dedicated mapper classes for each entity type
- Consistent transformation patterns across the application
- Clean separation of concerns
- Easy to maintain, test, and extend
- Standardized brief/detailed response patterns

## Mapper Files Structure

```
src/
├── brands/
│   ├── brand.mapper.ts      # Brand data transformations
│   ├── brand.service.ts     # Business logic only
│   └── brand.models.ts      # Response type definitions
├── categories/
│   ├── category.mapper.ts   # Category data transformations
│   ├── category.service.ts  # Business logic only
│   └── category.models.ts   # Response type definitions
└── products/
    ├── product.mapper.ts    # Product data transformations
    ├── product.service.ts   # Business logic only
    └── product.models.ts    # Response type definitions
```

## Standardized Response Types

### Brief vs Detailed Responses

Each entity follows a consistent pattern with two main response types:

#### Brief Response (for lists/references)
- Minimal data for performance
- Used in lists, dropdowns, references
- No populated relationships

#### Detailed Response (for single entity views)
- Complete data with relationships
- Used for single entity endpoints
- Safely populated relationships (no sensitive data)

## Implementation Examples

### Brand Mapper

```typescript
// Brief response for lists
BrandMapper.toBriefResponse(brand) → {
  id: string;
  name: string;
  description?: string;
  owner: string; // Just ID
  createdAt: Date;
  updatedAt: Date;
}

// Detailed response for single views
BrandMapper.toDetailedResponse(brand) → {
  id: string;
  name: string;
  description?: string;
  owner: {
    id: string;
    fullName: string;
    email: string;
    role: string;
  }; // Safe populated data
  createdAt: Date;
  updatedAt: Date;
}
```

### Category Mapper

```typescript
// Brief response
CategoryMapper.toBriefResponse(category) → {
  id: string;
  slug: string;
  content: LocalizedContent;
}

// Detailed response with localization
CategoryMapper.toDetailedResponse(category, includeChildren, language, localized)
```

### Product Mapper

```typescript
// Brief response for lists
ProductMapper.toBriefResponse(product) → {
  id: string;
  name: string;
  originalPrice: number;
  discount?: number;
  imagePaths: string[];
  // ... minimal fields
}

// Detailed response with relationships
ProductMapper.toDetailedResponse(product) → {
  // ... all product fields
  category: { /* populated category */ };
  brand: { /* populated brand */ };
}
```

## Security Benefits

### 🔒 No Sensitive Data Exposure
- Passwords, internal fields, and sensitive data are never included
- Only safe, necessary data is transformed
- Consistent filtering across all endpoints

### 🛡️ Safe Population
- Relationships are safely populated without exposing sensitive data
- Controlled data exposure based on response type needs

## Usage in Services

### Before
```typescript
// In service file (mixed responsibilities)
private formatBrandResponse(brand: any): BrandResponse {
  return {
    id: brand._id.toString(),
    name: brand.name,
    // ... transformation logic in service
  };
}
```

### After
```typescript
// In service file (clean business logic)
const brands = await BrandModel.find();
return {
  brands: BrandMapper.toBriefResponseArray(brands)
};
```

## API Endpoint Patterns

### List Endpoints (Brief Responses)
```
GET /api/v1/brands              → BrandBriefResponse[]
GET /api/v1/categories          → CategoryBriefResponse[]
GET /api/v1/products            → ProductBriefResponse[]
```

### Detail Endpoints (Detailed Responses)
```
GET /api/v1/brands/:id/categories  → BrandDetailedResponse + categories
GET /api/v1/categories/:id         → CategoryDetailedResponse
GET /api/v1/products/:id           → ProductDetailedResponse
```

## Testing Mappers

Each mapper can be easily unit tested:

```typescript
describe('BrandMapper', () => {
  it('should transform to brief response', () => {
    const brand = { /* mock brand */ };
    const result = BrandMapper.toBriefResponse(brand);
    expect(result).toEqual({ /* expected brief format */ });
  });

  it('should transform to detailed response', () => {
    const brand = { /* mock brand with populated owner */ };
    const result = BrandMapper.toDetailedResponse(brand);
    expect(result.owner).toHaveProperty('fullName');
    expect(result.owner).not.toHaveProperty('password');
  });
});
```

## Benefits Summary

✅ **Separation of Concerns**: Business logic stays in services, transformation in mappers
✅ **Consistency**: Standardized patterns across all entities
✅ **Security**: No sensitive data exposure, controlled population
✅ **Performance**: Brief responses for lists, detailed for single items
✅ **Maintainability**: Easy to modify transformation logic
✅ **Testability**: Mappers can be unit tested independently
✅ **Industry Standards**: Follows widely accepted patterns

## Migration Guide

When adding new endpoints or modifying existing ones:

1. Define response types in `*.models.ts`
2. Create transformation methods in `*.mapper.ts`
3. Use mappers in services instead of inline transformation
4. Choose appropriate response type (brief vs detailed)
5. Test transformation logic independently

This architecture ensures consistent, secure, and maintainable data transformation across the entire application.