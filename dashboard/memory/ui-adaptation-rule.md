---
name: ui-adaptation-rule
description: Rule for adapting existing UI to match API contracts — comment don't delete, rename don't wrap
metadata:
  type: feedback
---

When wiring UI to backend APIs, adapt existing widgets rather than creating new ones:

1. **Rename, don't wrap**: If a UI field label doesn't match the API field name, update the label text in place. Never create a parallel widget.
2. **Comment, don't delete**: If a UI element has no API equivalent and cannot be populated, comment it out in-place with a `// TODO:` comment above it explaining why it is deferred. Never delete it.
3. **No new components**: Only edit, comment, or copy existing widgets with minor detail changes (e.g. header text). Do not introduce new widget classes.

**Why:** Requested by user in feature 003 spec. Prevents premature deletion of UI that may be implemented later, and keeps the codebase lean by reusing existing components.

**How to apply:** Every time a UI change is needed to match an API, check if renaming or commenting satisfies the need before creating anything new. [[project-auth-admin-api]]
