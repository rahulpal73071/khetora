import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/mandi_price_model.dart';

class MandiFilters {
  final String? state;
  final String? district;
  final String? commodity;

  const MandiFilters({this.state, this.district, this.commodity});

  Map<String, dynamic> toQueryParams() => {
        if (state != null) 'state': state,
        if (district != null) 'district': district,
        if (commodity != null) 'commodity__icontains': commodity,
      };
}

class MandiRepository {
  final _dio = DioClient().dio;

  Future<List<MandiPriceModel>> fetchPrices({MandiFilters filters = const MandiFilters()}) async {
    final response = await _dio.get(ApiEndpoints.mandiPrices, queryParameters: filters.toQueryParams());
    return (response.data['results'] as List).map((e) => MandiPriceModel.fromJson(e)).toList();
  }
}
