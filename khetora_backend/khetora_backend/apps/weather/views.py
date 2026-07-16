from rest_framework import status
from rest_framework.response import Response
from rest_framework.views import APIView

from .services import WeatherServiceError, get_weather_for_location


class WeatherView(APIView):
    """GET /api/v1/weather/?lat=..&lng=.. - current conditions + 7-day forecast + farming tip."""

    def get(self, request):
        lat = request.query_params.get('lat')
        lng = request.query_params.get('lng')

        if not lat or not lng:
            user = request.user
            if user.latitude is None or user.longitude is None:
                return Response(
                    {'detail': 'Location required: pass ?lat=&lng= or set your location in your profile.'},
                    status=status.HTTP_400_BAD_REQUEST,
                )
            lat, lng = user.latitude, user.longitude

        try:
            data = get_weather_for_location(float(lat), float(lng))
        except WeatherServiceError as exc:
            return Response({'detail': str(exc)}, status=status.HTTP_503_SERVICE_UNAVAILABLE)

        return Response(data)
