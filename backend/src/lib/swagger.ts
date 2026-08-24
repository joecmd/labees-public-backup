import {
  extendZodWithOpenApi,
  OpenApiGeneratorV3,
  OpenAPIRegistry,
} from '@asteasolutions/zod-to-openapi';
import { z } from 'zod';

// Extend Zod with OpenAPI capabilities
extendZodWithOpenApi(z);

export const registry = new OpenAPIRegistry();

// Define a Bearer Auth security scheme for protected routes
export const bearerAuth = registry.registerComponent(
  'securitySchemes',
  'bearerAuth',
  {
    type: 'http',
    scheme: 'bearer',
    bearerFormat: 'JWT',
  }
);

export function generateOpenApiDocument() {
  const generator = new OpenApiGeneratorV3(registry.definitions);

  return generator.generateDocument({
    openapi: '3.0.0',
    info: {
      title: 'Labees API',
      version: '1.0.0',
      description: 'API documentation for the Labees E-commerce platform.',
    },
    servers: [
      { url: 'http://localhost:3032/api/v1', description: 'Local Server' },
      {
        url: 'https://labees-api-staging.61e1y9k3c3q4p.eu-central-1.cs.amazonlightsail.com/api/v1',
        description: 'Staging Server',
      },
    ],
  });
}
