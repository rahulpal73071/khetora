class EquipmentImage {
  final int id;
  final String image;
  final bool isCover;

  EquipmentImage({required this.id, required this.image, required this.isCover});

  factory EquipmentImage.fromJson(Map<String, dynamic> json) => EquipmentImage(
        id: json['id'] as int,
        image: json['image'] as String,
        isCover: json['is_cover'] as bool? ?? false,
      );
}

class EquipmentModel {
  final int id;
  final String category;
  final String? categoryDisplay;
  final String? brandModel;
  final String title;
  final String? description;
  final double price;
  final String pricingUnit;
  final String village;
  final String district;
  final String state;
  final double latitude;
  final double longitude;
  final String? contactPhone;
  final bool isAvailable;
  final String? coverImage;
  final List<EquipmentImage> images;
  final String? ownerName;
  final int? owner;
  final double? distanceKm;

  EquipmentModel({
    required this.id,
    required this.category,
    this.categoryDisplay,
    this.brandModel,
    required this.title,
    this.description,
    required this.price,
    required this.pricingUnit,
    required this.village,
    required this.district,
    required this.state,
    required this.latitude,
    required this.longitude,
    this.contactPhone,
    required this.isAvailable,
    this.coverImage,
    this.images = const [],
    this.ownerName,
    this.owner,
    this.distanceKm,
  });

  factory EquipmentModel.fromJson(Map<String, dynamic> json) {
    return EquipmentModel(
      id: json['id'] as int,
      category: json['category'] as String,
      categoryDisplay: json['category_display'] as String?,
      brandModel: json['brand_model'] as String?,
      title: json['title'] as String,
      description: json['description'] as String?,
      price: double.parse(json['price'].toString()),
      pricingUnit: json['pricing_unit'] as String,
      village: json['village'] as String,
      district: json['district'] as String,
      state: json['state'] as String,
      latitude: double.parse(json['latitude'].toString()),
      longitude: double.parse(json['longitude'].toString()),
      contactPhone: json['contact_phone'] as String?,
      isAvailable: json['is_available'] as bool? ?? true,
      coverImage: json['cover_image'] as String?,
      images: (json['images'] as List<dynamic>? ?? []).map((e) => EquipmentImage.fromJson(e)).toList(),
      ownerName: json['owner_name'] as String?,
      owner: json['owner'] as int?,
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
    );
  }
}
