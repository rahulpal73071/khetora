class DailyForecast {
  final DateTime date;
  final String condition;
  final int conditionCode;
  final double tempMax;
  final double tempMin;
  final double precipitationMm;
  final double windSpeedMax;

  DailyForecast({
    required this.date,
    required this.condition,
    required this.conditionCode,
    required this.tempMax,
    required this.tempMin,
    required this.precipitationMm,
    required this.windSpeedMax,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> json) => DailyForecast(
        date: DateTime.parse(json['date'] as String),
        condition: json['condition'] as String,
        conditionCode: json['condition_code'] as int,
        tempMax: (json['temp_max'] as num).toDouble(),
        tempMin: (json['temp_min'] as num).toDouble(),
        precipitationMm: (json['precipitation_mm'] as num).toDouble(),
        windSpeedMax: (json['wind_speed_max'] as num).toDouble(),
      );
}

class WeatherModel {
  final double temperature;
  final double humidity;
  final double windSpeed;
  final String condition;
  final int conditionCode;
  final String? sunrise;
  final String? sunset;
  final String agricultureTip;
  final List<DailyForecast> forecast;

  WeatherModel({
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.condition,
    required this.conditionCode,
    this.sunrise,
    this.sunset,
    required this.agricultureTip,
    required this.forecast,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return WeatherModel(
      temperature: (current['temperature'] as num).toDouble(),
      humidity: (current['humidity'] as num).toDouble(),
      windSpeed: (current['wind_speed'] as num).toDouble(),
      condition: current['condition'] as String,
      conditionCode: current['condition_code'] as int,
      sunrise: json['sunrise'] as String?,
      sunset: json['sunset'] as String?,
      agricultureTip: json['agriculture_tip'] as String,
      forecast: (json['forecast_7_day'] as List<dynamic>).map((e) => DailyForecast.fromJson(e)).toList(),
    );
  }
}
