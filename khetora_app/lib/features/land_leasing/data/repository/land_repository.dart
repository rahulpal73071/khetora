import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/land_listing_model.dart';

class LandListingFilters {
  final String? state;
  final String? district;
  final String? irrigationType;
  final String? soilType;
  final double? minArea;
  final double? maxArea;
  final double? minRent;
  final double? maxRent;
  final double? lat;
  final double? lng;
  final String? search;

  const LandListingFilters({
    this.state,
    this.district,
    this.irrigationType,
    this.soilType,
    this.minArea,
    this.maxArea,
    this.minRent,
    this.maxRent,
    this.lat,
    this.lng,
    this.search,
  });

  Map<String, dynamic> toQueryParams() => {
        if (state != null) 'state': state,
        if (district != null) 'district': district,
        if (irrigationType != null) 'irrigation_type': irrigationType,
        if (soilType != null) 'soil_type': soilType,
        if (minArea != null) 'min_area': minArea,
        if (maxArea != null) 'max_area': maxArea,
        if (minRent != null) 'min_rent': minRent,
        if (maxRent != null) 'max_rent': maxRent,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
        if (search != null && search!.isNotEmpty) 'search': search,
      };
}

class PaginatedResult<T> {
  final List<T> results;
  final bool hasNext;
  final int count;
  const PaginatedResult({required this.results, required this.hasNext, required this.count});
}

class LandRepository {
  final _dio = DioClient().dio;

  Future<PaginatedResult<LandListingModel>> fetchListings({
    LandListingFilters filters = const LandListingFilters(),
    int page = 1,
  }) async {
    final response = await _dio.get(ApiEndpoints.landListings, queryParameters: {
      ...filters.toQueryParams(),
      'page': page,
    });
    final data = response.data as Map<String, dynamic>;
    return PaginatedResult(
      results: (data['results'] as List).map((e) => LandListingModel.fromJson(e)).toList(),
      hasNext: data['next'] != null,
      count: data['count'] as int,
    );
  }

  Future<LandListingModel> fetchDetail(int id) async {
    final response = await _dio.get(ApiEndpoints.landListingDetail(id));
    return LandListingModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<LandListingModel>> fetchMyListings() async {
    final response = await _dio.get(ApiEndpoints.myLandListings);
    return (response.data['results'] as List).map((e) => LandListingModel.fromJson(e)).toList();
  }

  Future<LandListingModel> createListing({
    required Map<String, dynamic> fields,
    required List<File> images,
  }) async {
    final formData = FormData.fromMap({
      ...fields,
      'uploaded_images': [
        for (final image in images) await MultipartFile.fromFile(image.path, filename: image.path.split('/').last),
      ],
    });
    final response = await _dio.post(ApiEndpoints.landListings, data: formData);
    return LandListingModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> markAsLeased(int id) => _dio.post(ApiEndpoints.landListingMarkLeased(id));

  Future<void> deleteListing(int id) => _dio.delete(ApiEndpoints.landListingDetail(id));
}
