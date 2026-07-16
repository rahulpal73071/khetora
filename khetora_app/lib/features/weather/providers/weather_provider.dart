import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../data/models/weather_model.dart';
import '../data/repository/weather_repository.dart';

final weatherRepositoryProvider = Provider((ref) => WeatherRepository());

/// Fetches the device's current GPS position once per app session for the
/// weather/home screen. Falls back gracefully (returns null) if the user
/// denies permission - the backend will then fall back to their saved
/// profile village/district coordinates.
final currentPositionProvider = FutureProvider<Position?>((ref) async {
  try {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever || permission == LocationPermission.denied) {
      return null;
    }
    return await Geolocator.getCurrentPosition();
  } catch (_) {
    return null;
  }
});

final weatherProvider = FutureProvider<WeatherModel>((ref) async {
  final position = await ref.watch(currentPositionProvider.future);
  return ref.watch(weatherRepositoryProvider).fetchWeather(lat: position?.latitude, lng: position?.longitude);
});
