class HomeSectionModel {
  const HomeSectionModel({
    required this.id,
    required this.section,
    required this.entityId,
    required this.imageUrl,
    required this.title,
    required this.isActive,
    required this.order,
  });

  final String id;
  final String section;
  final String entityId;
  final String imageUrl;
  final String title;
  final bool isActive;
  final int order;

  factory HomeSectionModel.fromJson(Map<String, dynamic> json) {
    final embedded = json['brand'] ?? json['product'];
    final entity = embedded is Map ? embedded : const <String, dynamic>{};
    final images = entity['imagePaths'];
    final sourceImage =
        entity['logoUrl'] ??
        entity['imageUrl'] ??
        entity['coverUrl'] ??
        (images is List && images.isNotEmpty ? images.first : null);

    return HomeSectionModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      section: (json['section'] ?? '').toString(),
      entityId: (json['entityId'] ?? entity['id'] ?? entity['_id'] ?? '')
          .toString(),
      imageUrl: (json['imageUrl'] ?? sourceImage ?? '').toString(),
      title: _localizedName(entity).isNotEmpty
          ? _localizedName(entity)
          : ((json['section'] ?? '').toString() == 'popularBrands'
                ? 'Unavailable designer — remove this slot'
                : 'Unavailable product — remove this slot'),
      isActive: json['isActive'] as bool? ?? true,
      order: (json['order'] as num?)?.toInt() ?? 0,
    );
  }

  static String _localizedName(Map entity) {
    final raw = entity['name'] ?? entity['content'];
    if (raw is String && raw.trim().isNotEmpty) return raw;
    if (raw is Map) {
      if (raw['name'] is String) return raw['name'] as String;
      final en = raw['en'];
      if (en is Map && en['name'] is String) return en['name'] as String;
      final ar = raw['ar'];
      if (ar is Map && ar['name'] is String) return ar['name'] as String;
    }
    return entity['slug']?.toString() ?? '';
  }
}

class HomeSectionsListResponse {
  const HomeSectionsListResponse({required this.entries});

  final List<HomeSectionModel> entries;

  factory HomeSectionsListResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final rawEntries = data is Map ? data['entries'] : null;
    return HomeSectionsListResponse(
      entries: rawEntries is List
          ? rawEntries
                .whereType<Map>()
                .map(
                  (entry) => HomeSectionModel.fromJson(
                    Map<String, dynamic>.from(entry),
                  ),
                )
                .toList()
          : const [],
    );
  }
}

class HomeSectionTargetOption {
  const HomeSectionTargetOption({
    required this.id,
    required this.name,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final String imageUrl;
}
