---
name: project-auth-admin-api
description: Feature 003 — Auth login + all admin APIs wired to real backend; other auth flows remain stubs
metadata:
  type: project
---

Feature branch `003-auth-admin-api-impl` implements:
- **Auth login only**: `POST /api/v1/auth/login` replaces the stub; Create Account, Forgot Password, OTP, and New Password flows remain stubs with `// TODO:` markers.
- **All admin APIs**: Dashboard stats/chart, Users Management (CRUD + vendor creation flow), Vendor Details, Customer Details, Orders Management (list/detail/status update), Returns/Issues, System Settings, Shared Edit Profile + Change Password.

**Why:** Admin dashboard is the current focus; other auth flows (self-registration) don't apply to the admin context.

**How to apply:** When working in auth or admin features, remember login is real but all other auth Cubit methods are stubs pending future work. Admin data layer (Retrofit services, models, repos) is expected to exist after this feature. [[ui-adaptation-rule]]
