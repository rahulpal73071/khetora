class CropImage {
  final int id;
  final String image;
  final bool isCover;
  CropImage({required this.id, required this.image, required this.isCover});
  factory CropImage.fromJson(Map<String, dynamic> json) => CropImage(id: json['id'] as int, image: json['image'] as String, isCover: json['is_cover'] as bool? ?? false);
}

class CropListingModel {
  final int id;
  final String cropName;
  final String? variety;
  final String? description;
  final double quantity;
  final String quantityUnit;
  final double expectedPricePerUnit;
  final DateTime harvestDate;
  final String village;
  final String district;
  final String state;
  final double latitude;
  final double longitude;
  final bool isSold;
  final String? coverImage;
  final List<CropImage> images;
  final String? sellerName;
  final String? sellerPhone;
  final int? seller;
  final double? distanceKm;

  CropListingModel({
    required this.id,
    required this.cropName,
    this.variety,
    this.description,
    required this.quantity,
    required this.quantityUnit,
    required this.expectedPricePerUnit,
    required this.harvestDate,
    required this.village,
    required this.district,
    required this.state,
    required this.latitude,
    required this.longitude,
    required this.isSold,
    this.coverImage,
    this.images = const [],
    this.sellerName,
    this.sellerPhone,
    this.seller,
    this.distanceKm,
  });

  factory CropListingModel.fromJson(Map<String, dynamic> json) {
    return CropListingModel(
      id: json['id'] as int,
      cropName: json['crop_name'] as String,
      variety: json['variety'] as String?,
      description: json['description'] as String?,
      quantity: double.parse(json['quantity'].toString()),
      quantityUnit: json['quantity_unit'] as String,
      expectedPricePerUnit: double.parse(json['expected_price_per_unit'].toString()),
      harvestDate: DateTime.parse(json['harvest_date'] as String),
      village: json['village'] as String,
      district: json['district'] as String,
      state: json['state'] as String,
      latitude: double.parse(json['latitude'].toString()),
      longitude: double.parse(json['longitude'].toString()),
      isSold: json['is_sold'] as bool? ?? false,
      coverImage: json['cover_image'] as String?,
      images: (json['images'] as List<dynamic>? ?? []).map((e) => CropImage.fromJson(e)).toList(),
      sellerName: json['seller_name'] as String?,
      sellerPhone: json['seller_phone'] as String?,
      seller: json['seller'] as int?,
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
    );
  }
}
