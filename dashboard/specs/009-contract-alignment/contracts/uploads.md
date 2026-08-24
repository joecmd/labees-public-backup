# Contract: Uploads

## Upload Image
- **Endpoint**: `POST /api/v1/uploads/images`
- **Auth**: `customer | brand_owner | admin`
- **Headers**: `Authorization: Bearer <token>`, `Content-Type: multipart/form-data`
- **Body**: multipart field **`file`** (file). Formats: jpg, png, webp.
- **Response**:
```json
{ "success": true, "data": { "fileId": "…", "url": "https://cdn…/img.jpg" } }
```

### Dashboard binding
- `UploadApiService.uploadImage` → `@Part(name: 'file')` (backend expects `file`).
- Consumers use `data.url` then save it on the parent resource:
  - avatar → `PUT /users/profile { avatarUrl }`
  - brand logo/cover → brand create/update `logoUrl`/`imageUrl`/`coverUrl`
  - product images → product create/update `images[]`
