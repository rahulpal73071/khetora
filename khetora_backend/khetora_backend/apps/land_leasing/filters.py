import django_filters as filters

from .models import LandListing


class LandListingFilter(filters.FilterSet):
    min_area = filters.NumberFilter(field_name='area_in_acres', lookup_expr='gte')
    max_area = filters.NumberFilter(field_name='area_in_acres', lookup_expr='lte')
    min_rent = filters.NumberFilter(field_name='expected_rent_per_acre', lookup_expr='gte')
    max_rent = filters.NumberFilter(field_name='expected_rent_per_acre', lookup_expr='lte')

    class Meta:
        model = LandListing
        fields = {
            'state': ['exact'],
            'district': ['exact'],
            'village': ['exact'],
            'irrigation_type': ['exact'],
            'water_source': ['exact'],
            'soil_type': ['exact'],
            'has_road_access': ['exact'],
            'is_leased': ['exact'],
        }
