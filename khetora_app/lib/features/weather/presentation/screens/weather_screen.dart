import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../providers/weather_provider.dart';
import '../widgets/weather_icon.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(weatherProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Weather')),
      body: weatherAsync.when(
        loading: () => const LoadingSpinner(message: 'Fetching the latest forecast...'),
        error: (error, _) => ErrorStateWidget(message: DioClient.toApiException(error).message, onRetry: () => ref.refresh(weatherProvider)),
        data: (weather) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(weatherProvider),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(20)),
                child: Column(
                  children: [
                    WeatherIcon(conditionCode: weather.conditionCode, size: 64),
                    const SizedBox(height: 8),
                    Text('${weather.temperature.round()}°C', style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w700, color: AppColors.primaryDark)),
                    Text(weather.condition, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _infoTile(Icons.water_drop_outlined, 'Humidity', '${weather.humidity.round()}%'),
                        _infoTile(Icons.air_rounded, 'Wind', '${weather.windSpeed.round()} km/h'),
                        if (weather.sunrise != null) _infoTile(Icons.wb_twilight_rounded, 'Sunrise', DateFormat('h:mm a').format(DateTime.parse(weather.sunrise!))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.accentLight.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [
                    const Icon(Icons.tips_and_updates_outlined, color: AppColors.accentDark),
                    const SizedBox(width: 12),
                    Expanded(child: Text(weather.agricultureTip, style: const TextStyle(color: AppColors.accentDark, fontWeight: FontWeight.w500))),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('7-Day Forecast', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              ...weather.forecast.map((day) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
                      child: Row(
                        children: [
                          SizedBox(width: 90, child: Text(DateFormat('EEE, d MMM').format(day.date), style: const TextStyle(fontWeight: FontWeight.w600))),
                          WeatherIcon(conditionCode: day.conditionCode, size: 28),
                          const Spacer(),
                          Text('${day.tempMin.round()}° / ${day.tempMax.round()}°', style: const TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primaryDark),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}
