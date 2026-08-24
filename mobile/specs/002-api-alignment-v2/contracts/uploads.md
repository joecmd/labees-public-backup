# Contract — Image Upload

Source: `api-alignment-report-2.md` §4.

## `POST /uploads/images`

- Multipart field name: `file` — already correct in [order_issues_api_service.dart](../../../lib/features/help_center/data/apis/order_issues_api_service.dart#L30-L33). No code change for the request side.
- App change: response model gains `fileId`. Update [image_upload_response_model.dart](../../../lib/features/help_center/data/models/image_upload_response_model.dart).

### Request

| Field | Type | Required | Constraints |
|-------|------|----------|-------------|
| `file` | binary | ✅ | JPG, PNG, WebP — max 5 MB |

### 201 Response

```json
{
  "success": true,
  "data": {
    "fileId": "<ObjectId>",
    "imageUrl": "https://cdn.labees.com/..."
  }
}
```

### Updated `ImageUploadDataModel`

```dart
@JsonSerializable()
class ImageUploadDataModel {
  final String fileId;
  final String imageUrl;

  ImageUploadDataModel({ required this.fileId, required this.imageUrl });

  factory ImageUploadDataModel.fromJson(Map<String, dynamic> json) =>
      _$ImageUploadDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$ImageUploadDataModelToJson(this);
}
```

### Cubit impact

`HelpCenterCubit.uploadImage` currently appends `data.imageUrl` to a `List<String>`. Replace with per-screen `List<UploadedFile>` (record/value-object holding `(fileId, imageUrl)`). The `imageUploadSuccess` state variant carries the full `UploadedFile` so screens can both render the preview AND collect the `fileId` for issue submission.

### Errors

| Status | When |
|--------|------|
| `400` | Missing `file`, unsupported MIME, or `> 5 MB` |
