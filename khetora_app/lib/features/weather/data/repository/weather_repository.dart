import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/weather_model.dart';

class WeatherRepository {
  final _dio = DioClient().dio;

  Future<WeatherModel> fetchWeather({double? lat, double? lng}) async {
    final response = await _dio.get(ApiEndpoints.weather, queryParameters: {
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
    });
    return WeatherModel.fromJson(response.data as Map<String, dynamic>);
  }
}
