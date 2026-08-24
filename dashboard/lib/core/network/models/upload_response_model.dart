import 'package:json_annotation/json_annotation.dart';

part 'upload_response_model.g.dart';

/// `POST /files/upload` returns a flat object — `{ "id": "...", "url": "..." }` —
/// with no `{ success, data }` envelope, so this model maps the root JSON directly.
@JsonSerializable()
class UploadResponseData {
  final String id;
  final String url;

  const UploadResponseData({required this.id, required this.url});

  factory UploadResponseData.fromJson(Map<String, dynamic> json) =>
      _$UploadResponseDataFromJson(json);

  Map<String, dynamic> toJson() => _$UploadResponseDataToJson(this);
}
