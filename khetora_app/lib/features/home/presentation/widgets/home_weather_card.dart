import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../weather/presentation/widgets/weather_icon.dart';
import '../../../weather/providers/weather_provider.dart';

class HomeWeatherCard extends ConsumerWidget {
  const HomeWeatherCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(weatherProvider);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => context.push(AppRoutes.weather),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(18)),
        child: weatherAsync.when(
          loading: () => const SizedBox(height: 60, child: Center(child: CircularProgressIndicator())),
          error: (_, __) => const Text('Weather unavailable right now', style: TextStyle(color: AppColors.textSecondary)),
          data: (weather) => Row(
            children: [
              WeatherIcon(conditionCode: weather.conditionCode, size: 44),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${weather.temperature.round()}°C · ${weather.condition}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.primaryDark)),
                    const SizedBox(height: 2),
                    Text(weather.agricultureTip, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.primaryDark),
            ],
          ),
        ),
      ),
    );
  }
}
