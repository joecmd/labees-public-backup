import 'package:json_annotation/json_annotation.dart';

part 'update_profile_request_body_model.g.dart';

@JsonSerializable(createFactory: false)
class UpdateProfileRequestBodyModel {
  final String fullName;

  UpdateProfileRequestBodyModel({required this.fullName});

  Map<String, dynamic> toJson() => _$UpdateProfileRequestBodyModelToJson(this);
}
