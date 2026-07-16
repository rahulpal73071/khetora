class UserModel {
  final int id;
  final String phoneNumber;
  final String fullName;
  final String? profilePhoto;
  final String userType;
  final String village;
  final String district;
  final String state;
  final double? latitude;
  final double? longitude;
  final String preferredLanguage;
  final bool isPhoneVerified;

  UserModel({
    required this.id,
    required this.phoneNumber,
    required this.fullName,
    this.profilePhoto,
    required this.userType,
    required this.village,
    required this.district,
    required this.state,
    this.latitude,
    this.longitude,
    required this.preferredLanguage,
    required this.isPhoneVerified,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      phoneNumber: json['phone_number'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      profilePhoto: json['profile_photo'] as String?,
      userType: json['user_type'] as String? ?? 'farmer',
      village: json['village'] as String? ?? '',
      district: json['district'] as String? ?? '',
      state: json['state'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      preferredLanguage: json['preferred_language'] as String? ?? 'en',
      isPhoneVerified: json['is_phone_verified'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'phone_number': phoneNumber,
        'full_name': fullName,
        'profile_photo': profilePhoto,
        'user_type': userType,
        'village': village,
        'district': district,
        'state': state,
        'latitude': latitude,
        'longitude': longitude,
        'preferred_language': preferredLanguage,
        'is_phone_verified': isPhoneVerified,
      };

  UserModel copyWith({String? fullName, String? village, String? district, String? state, String? userType}) {
    return UserModel(
      id: id,
      phoneNumber: phoneNumber,
      fullName: fullName ?? this.fullName,
      profilePhoto: profilePhoto,
      userType: userType ?? this.userType,
      village: village ?? this.village,
      district: district ?? this.district,
      state: state ?? this.state,
      latitude: latitude,
      longitude: longitude,
      preferredLanguage: preferredLanguage,
      isPhoneVerified: isPhoneVerified,
    );
  }
}
