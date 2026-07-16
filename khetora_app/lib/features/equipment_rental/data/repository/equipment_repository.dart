import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../land_leasing/data/repository/land_repository.dart' show PaginatedResult;
import '../models/equipment_model.dart';

class EquipmentFilters {
  final String? category;
  final String? state;
  final String? district;
  final double? minPrice;
  final double? maxPrice;
  final double? lat;
  final double? lng;
  final String? search;

  const EquipmentFilters({this.category, this.state, this.district, this.minPrice, this.maxPrice, this.lat, this.lng, this.search});

  Map<String, dynamic> toQueryParams() => {
        if (category != null) 'category': category,
        if (state != null) 'state': state,
        if (district != null) 'district': district,
        if (minPrice != null) 'min_price': minPrice,
        if (maxPrice != null) 'max_price': maxPrice,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
        if (search != null && search!.isNotEmpty) 'search': search,
      };
}

class EquipmentRepository {
  final _dio = DioClient().dio;

  Future<PaginatedResult<EquipmentModel>> fetchListings({EquipmentFilters filters = const EquipmentFilters(), int page = 1}) async {
    final response = await _dio.get(ApiEndpoints.equipmentListings, queryParameters: {...filters.toQueryParams(), 'page': page});
    final data = response.data as Map<String, dynamic>;
    return PaginatedResult(
      results: (data['results'] as List).map((e) => EquipmentModel.fromJson(e)).toList(),
      hasNext: data['next'] != null,
      count: data['count'] as int,
    );
  }

  Future<EquipmentModel> fetchDetail(int id) async {
    final response = await _dio.get(ApiEndpoints.equipmentListingDetail(id));
    return EquipmentModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<EquipmentModel>> fetchMyListings() async {
    final response = await _dio.get(ApiEndpoints.myEquipmentListings);
    return (response.data['results'] as List).map((e) => EquipmentModel.fromJson(e)).toList();
  }

  Future<EquipmentModel> createListing({required Map<String, dynamic> fields, required List<File> images}) async {
    final formData = FormData.fromMap({
      ...fields,
      'uploaded_images': [for (final img in images) await MultipartFile.fromFile(img.path, filename: img.path.split('/').last)],
    });
    final response = await _dio.post(ApiEndpoints.equipmentListings, data: formData);
    return EquipmentModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteListing(int id) => _dio.delete(ApiEndpoints.equipmentListingDetail(id));
}
