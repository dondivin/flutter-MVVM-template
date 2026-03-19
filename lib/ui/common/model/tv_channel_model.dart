class TvChannelModel {
  final String id;
  final String name;
  final String? logoUrl;
  final String? category;
  final String? country;
  final String streamUrl;
  final String? quality;

  const TvChannelModel({
    required this.id,
    required this.name,
    this.logoUrl,
    this.category,
    this.country,
    required this.streamUrl,
    this.quality,
  });

  factory TvChannelModel.fromJson(Map<String, dynamic> json) {
    return TvChannelModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      logoUrl: json['logo'] as String? ?? json['logoUrl'] as String?,
      category: json['category'] as String? ?? json['groupTitle'] as String?,
      country: json['country'] as String?,
      streamUrl: json['streamUrl'] as String? ?? json['url'] as String? ?? '',
      quality: json['quality'] as String?,
    );
  }

  factory TvChannelModel.fromM3u({
    required String name,
    required String url,
    String? logo,
    String? group,
    String? id,
  }) {
    return TvChannelModel(
      id: id ?? name.hashCode.toString(),
      name: name,
      logoUrl: logo,
      category: group,
      streamUrl: url,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'logo': logoUrl,
        'category': category,
        'country': country,
        'streamUrl': streamUrl,
        'quality': quality,
      };
}
