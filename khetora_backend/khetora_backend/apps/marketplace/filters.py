import django_filters as filters

from .models import CropListing


class CropListingFilter(filters.FilterSet):
    min_price = filters.NumberFilter(field_name='expected_price_per_unit', lookup_expr='gte')
    max_price = filters.NumberFilter(field_name='expected_price_per_unit', lookup_expr='lte')
    harvest_after = filters.DateFilter(field_name='harvest_date', lookup_expr='gte')
    harvest_before = filters.DateFilter(field_name='harvest_date', lookup_expr='lte')

    class Meta:
        model = CropListing
        fields = {
            'crop_name': ['exact', 'icontains'],
            'state': ['exact'],
            'district': ['exact'],
            'is_sold': ['exact'],
        }
