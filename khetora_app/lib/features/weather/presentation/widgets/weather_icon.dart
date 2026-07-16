import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Maps Open-Meteo WMO weather codes to a Material icon + color, avoiding
/// any dependency on a paid icon pack.
class WeatherIcon extends StatelessWidget {
  final int conditionCode;
  final double size;

  const WeatherIcon({super.key, required this.conditionCode, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _iconFor(conditionCode);
    return Icon(icon, size: size, color: color);
  }

  (IconData, Color) _iconFor(int code) {
    if (code == 0 || code == 1) return (Icons.wb_sunny_rounded, AppColors.sunny);
    if (code == 2 || code == 3) return (Icons.wb_cloudy_rounded, AppColors.cloudy);
    if (code == 45 || code == 48) return (Icons.foggy, AppColors.cloudy);
    if (code >= 51 && code <= 65) return (Icons.grain_rounded, AppColors.rainy);
    if (code >= 71 && code <= 75) return (Icons.ac_unit_rounded, AppColors.info);
    if (code >= 80 && code <= 82) return (Icons.water_drop_rounded, AppColors.rainy);
    if (code >= 95) return (Icons.thunderstorm_rounded, AppColors.warning);
    return (Icons.cloud_outlined, AppColors.cloudy);
  }
}
