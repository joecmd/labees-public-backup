class HomeSectionRequestModel {
  const HomeSectionRequestModel({
    required this.section,
    required this.entityId,
    this.imageUrl,
    required this.isActive,
    required this.order,
  });

  final String section;
  final String entityId;
  final String? imageUrl;
  final bool isActive;
  final int order;

  Map<String, dynamic> toJson() => {
    'section': section,
    'entityId': entityId,
    if (imageUrl != null) 'imageUrl': imageUrl,
    'isActive': isActive,
    'order': order,
  };
}
