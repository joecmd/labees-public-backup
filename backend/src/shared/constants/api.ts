/**
 * API Routes Constants
 */
export const API_ROUTES = {
  BASE: '/api',
  VERSION_1: '/v1',
  AUTH: '/auth',
  USERS: '/users',
  // Add more routes as needed
} as const;

/**
 * Full API Paths
 */
export const API_PATHS = {
  V1: {
    AUTH: `${API_ROUTES.BASE}${API_ROUTES.VERSION_1}${API_ROUTES.AUTH}`,
    USERS: `${API_ROUTES.BASE}${API_ROUTES.VERSION_1}${API_ROUTES.USERS}`,
  },
} as const;

/**
 * API Response Status
 */
export const API_STATUS = {
  SUCCESS: 'success',
  ERROR: 'error',
  FAIL: 'fail',
} as const;
