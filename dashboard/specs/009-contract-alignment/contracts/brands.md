# Contract: Brand Create + Store Profile

Base: `/api/v1`. Localized name/description envelope: `{ en:{name,description}, ar:{name,description} }`.

## Create Brand — `POST /brands` (admin | super_admin)
```json
{
  "name": { "en": {"name":"…"}, "ar": {"name":"…"} },
  "description": { "en": {"name":"…"}, "ar": {"name":"…"} },
  "logoUrl": "https://…",
  "categoryIds": ["…"],
  "contact": { "phone":"…", "email":"…", "whatsapp":"…" },
  "location": { "address":"…", "city":"…", "country":"…", "coordinates": { "lat":24.7, "lng":46.6 } },
  "socialLinks": [ { "platform":"instagram", "url":"https://…" } ]
}
```
`contact`, `location`, `socialLinks` all optional; sub-fields optional.

## Get My Brand — `GET /brands/me` (brand_owner)
Returns `data.brand` with localized `name`/`description`, `categoryIds`, `imageUrl`, `contact`, `location`, `socialLinks`, `owner`.

## Update Brand (Store Profile) — `PUT /brands/{brandId}` (brand_owner)
Body (all optional): `name`, `description`, `imageUrl`/`logoUrl`/`coverUrl`, `categoryIds`, `contact`, `location`, `socialLinks`.
- `422` if removing a category that still has assigned products → surface message, keep edits.

### Dashboard binding
- New shared models: `BrandContact`, `BrandLocation` (+`BrandCoordinates`), `SocialLink` in `core/network/models/`.
- `BrandCreateRequestModel` (+contact, +location, +socialLinks).
- `UpdateBrandRequestModel` (+contact, +location, +socialLinks).
- `BrandDetailModel` / `BrandModel`: localized `name`/`description` + `categoryIds`, `contact`, `location`, `socialLinks`.
- `add_new_user_store_info_section.dart`: map phone/email/address/social URL into contract objects; derive social `platform` from host (fallback `other`).
- `edit_store_profile_sections.dart`: wire static Contact & Location section to controllers.
- `store_cubit.dart`: collect + submit contact/location/social; handle 422.
