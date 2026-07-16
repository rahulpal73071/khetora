import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../land_leasing/data/repository/land_repository.dart' show PaginatedResult;
import '../models/crop_listing_model.dart';

class CropFilters {
  final String? cropName;
  final String? state;
  final String? district;
  final double? minPrice;
  final double? maxPrice;
  final double? lat;
  final double? lng;
  final String? search;

  const CropFilters({this.cropName, this.state, this.district, this.minPrice, this.maxPrice, this.lat, this.lng, this.search});

  Map<String, dynamic> toQueryParams() => {
        if (cropName != null) 'crop_name': cropName,
        if (state != null) 'state': state,
        if (district != null) 'district': district,
        if (minPrice != null) 'min_price': minPrice,
        if (maxPrice != null) 'max_price': maxPrice,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
        if (search != null && search!.isNotEmpty) 'search': search,
      };
}

class MarketplaceRepository {
  final _dio = DioClient().dio;

  Future<PaginatedResult<CropListingModel>> fetchListings({CropFilters filters = const CropFilters(), int page = 1}) async {
    final response = await _dio.get(ApiEndpoints.cropListings, queryParameters: {...filters.toQueryParams(), 'page': page});
    final data = response.data as Map<String, dynamic>;
    return PaginatedResult(
      results: (data['results'] as List).map((e) => CropListingModel.fromJson(e)).toList(),
      hasNext: data['next'] != null,
      count: data['count'] as int,
    );
  }

  Future<CropListingModel> fetchDetail(int id) async {
    final response = await _dio.get(ApiEndpoints.cropListingDetail(id));
    return CropListingModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<CropListingModel>> fetchMyListings() async {
    final response = await _dio.get(ApiEndpoints.myCropListings);
    return (response.data['results'] as List).map((e) => CropListingModel.fromJson(e)).toList();
  }

  Future<CropListingModel> createListing({required Map<String, dynamic> fields, required List<File> images}) async {
    final formData = FormData.fromMap({
      ...fields,
      'uploaded_images': [for (final img in images) await MultipartFile.fromFile(img.path, filename: img.path.split('/').last)],
    });
    final response = await _dio.post(ApiEndpoints.cropListings, data: formData);
    return CropListingModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteListing(int id) => _dio.delete(ApiEndpoints.cropListingDetail(id));
}
