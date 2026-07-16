import logging

import requests
from django.conf import settings
from django.core.cache import cache

logger = logging.getLogger('khetora')

WEATHER_CODE_DESCRIPTIONS = {
    0: 'Clear sky', 1: 'Mainly clear', 2: 'Partly cloudy', 3: 'Overcast',
    45: 'Fog', 48: 'Depositing rime fog',
    51: 'Light drizzle', 53: 'Moderate drizzle', 55: 'Dense drizzle',
    61: 'Slight rain', 63: 'Moderate rain', 65: 'Heavy rain',
    71: 'Slight snow', 73: 'Moderate snow', 75: 'Heavy snow',
    80: 'Slight rain showers', 81: 'Moderate rain showers', 82: 'Violent rain showers',
    95: 'Thunderstorm', 96: 'Thunderstorm with hail', 99: 'Thunderstorm with heavy hail',
}

AGRICULTURE_TIPS = {
    'rain': 'Rain expected - delay pesticide/fertilizer spraying and check field drainage.',
    'clear': 'Clear skies are good for harvesting and sun-drying produce.',
    'wind': 'High winds expected - avoid spraying and secure any covered structures.',
    'default': 'Monitor your crops regularly and check the forecast before planning field work.',
}


class WeatherServiceError(Exception):
    pass


def get_weather_for_location(latitude: float, longitude: float) -> dict:
    """Fetches current conditions + 7-day forecast from Open-Meteo (free, no API key).
    Results are cached for 30 minutes per rounded lat/lng to stay well within
    fair-use limits and keep the home screen fast."""
    cache_key = f'weather:{round(latitude, 2)}:{round(longitude, 2)}'
    cached = cache.get(cache_key)
    if cached:
        return cached

    params = {
        'latitude': latitude,
        'longitude': longitude,
        'current': 'temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code,precipitation',
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum,sunrise,sunset,wind_speed_10m_max',
        'timezone': 'Asia/Kolkata',
        'forecast_days': 7,
    }

    try:
        response = requests.get(settings.OPEN_METEO_BASE_URL, params=params, timeout=10)
        response.raise_for_status()
        raw = response.json()
    except requests.RequestException as exc:
        logger.error('Open-Meteo request failed: %s', exc)
        raise WeatherServiceError('Unable to fetch weather data right now.') from exc

    result = _transform_weather_response(raw)
    cache.set(cache_key, result, timeout=60 * 30)
    return result


def _transform_weather_response(raw: dict) -> dict:
    current = raw.get('current', {})
    daily = raw.get('daily', {})

    current_code = current.get('weather_code', 0)
    forecast = []
    for i in range(len(daily.get('time', []))):
        code = daily['weather_code'][i]
        forecast.append({
            'date': daily['time'][i],
            'condition_code': code,
            'condition': WEATHER_CODE_DESCRIPTIONS.get(code, 'Unknown'),
            'temp_max': daily['temperature_2m_max'][i],
            'temp_min': daily['temperature_2m_min'][i],
            'precipitation_mm': daily['precipitation_sum'][i],
            'wind_speed_max': daily['wind_speed_10m_max'][i],
            'sunrise': daily['sunrise'][i],
            'sunset': daily['sunset'][i],
        })

    return {
        'current': {
            'temperature': current.get('temperature_2m'),
            'humidity': current.get('relative_humidity_2m'),
            'wind_speed': current.get('wind_speed_10m'),
            'precipitation_mm': current.get('precipitation'),
            'condition_code': current_code,
            'condition': WEATHER_CODE_DESCRIPTIONS.get(current_code, 'Unknown'),
        },
        'forecast_7_day': forecast,
        'sunrise': forecast[0]['sunrise'] if forecast else None,
        'sunset': forecast[0]['sunset'] if forecast else None,
        'agriculture_tip': _pick_agriculture_tip(current_code, current.get('wind_speed_10m', 0)),
    }


def _pick_agriculture_tip(condition_code: int, wind_speed: float) -> str:
    if condition_code >= 51:
        return AGRICULTURE_TIPS['rain']
    if wind_speed and wind_speed > 30:
        return AGRICULTURE_TIPS['wind']
    if condition_code in (0, 1):
        return AGRICULTURE_TIPS['clear']
    return AGRICULTURE_TIPS['default']
