import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';

class SavedListingModel {
  final int id;
  final String listingType;
  final int objectId;

  SavedListingModel({required this.id, required this.listingType, required this.objectId});

  factory SavedListingModel.fromJson(Map<String, dynamic> json) => SavedListingModel(
        id: json['id'] as int,
        listingType: json['listing_type'] as String,
        objectId: json['object_id'] as int,
      );
}

class SavedListingRepository {
  final _dio = DioClient().dio;

  Future<List<SavedListingModel>> fetchSaved({String? listingType}) async {
    final response = await _dio.get(ApiEndpoints.savedListings, queryParameters: {if (listingType != null) 'listing_type': listingType});
    return (response.data['results'] as List).map((e) => SavedListingModel.fromJson(e)).toList();
  }

  Future<void> save({required String listingType, required int objectId}) async {
    await _dio.post(ApiEndpoints.savedListings, data: {'listing_type': listingType, 'object_id': objectId});
  }

  Future<void> unsave(int savedListingId) => _dio.delete(ApiEndpoints.savedListingDelete(savedListingId));
}

final savedListingRepositoryProvider = Provider((ref) => SavedListingRepository());
