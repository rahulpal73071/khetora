class LandListingMedia {
  final int id;
  final String mediaType;
  final String file;
  final bool isCover;

  LandListingMedia({required this.id, required this.mediaType, required this.file, required this.isCover});

  factory LandListingMedia.fromJson(Map<String, dynamic> json) => LandListingMedia(
        id: json['id'] as int,
        mediaType: json['media_type'] as String,
        file: json['file'] as String,
        isCover: json['is_cover'] as bool? ?? false,
      );
}

class LandListingModel {
  final int id;
  final String title;
  final String? description;
  final String village;
  final String district;
  final String state;
  final double latitude;
  final double longitude;
  final double areaInAcres;
  final int leaseDurationValue;
  final String leaseDurationUnit;
  final double expectedRentPerAcre;
  final String irrigationType;
  final String? waterSource;
  final String soilType;
  final bool? hasRoadAccess;
  final String? previousCrop;
  final bool isLeased;
  final String? coverImage;
  final List<LandListingMedia> media;
  final String? ownerName;
  final String? ownerPhone;
  final int? owner;
  final double? distanceKm;
  final int viewCount;

  LandListingModel({
    required this.id,
    required this.title,
    this.description,
    required this.village,
    required this.district,
    required this.state,
    required this.latitude,
    required this.longitude,
    required this.areaInAcres,
    required this.leaseDurationValue,
    required this.leaseDurationUnit,
    required this.expectedRentPerAcre,
    required this.irrigationType,
    this.waterSource,
    required this.soilType,
    this.hasRoadAccess,
    this.previousCrop,
    required this.isLeased,
    this.coverImage,
    this.media = const [],
    this.ownerName,
    this.ownerPhone,
    this.owner,
    this.distanceKm,
    this.viewCount = 0,
  });

  factory LandListingModel.fromJson(Map<String, dynamic> json) {
    return LandListingModel(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String?,
      village: json['village'] as String,
      district: json['district'] as String,
      state: json['state'] as String,
      latitude: double.parse(json['latitude'].toString()),
      longitude: double.parse(json['longitude'].toString()),
      areaInAcres: double.parse(json['area_in_acres'].toString()),
      leaseDurationValue: json['lease_duration_value'] as int,
      leaseDurationUnit: json['lease_duration_unit'] as String,
      expectedRentPerAcre: double.parse(json['expected_rent_per_acre'].toString()),
      irrigationType: json['irrigation_type'] as String,
      waterSource: json['water_source'] as String?,
      soilType: json['soil_type'] as String,
      hasRoadAccess: json['has_road_access'] as bool?,
      previousCrop: json['previous_crop'] as String?,
      isLeased: json['is_leased'] as bool? ?? false,
      coverImage: json['cover_image'] as String?,
      media: (json['media'] as List<dynamic>? ?? []).map((e) => LandListingMedia.fromJson(e)).toList(),
      ownerName: json['owner_name'] as String?,
      ownerPhone: json['owner_phone'] as String?,
      owner: json['owner'] as int?,
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
      viewCount: json['view_count'] as int? ?? 0,
    );
  }
}
