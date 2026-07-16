import django_filters as filters

from .models import EquipmentListing


class EquipmentListingFilter(filters.FilterSet):
    min_price = filters.NumberFilter(field_name='price', lookup_expr='gte')
    max_price = filters.NumberFilter(field_name='price', lookup_expr='lte')

    class Meta:
        model = EquipmentListing
        fields = {
            'category': ['exact'],
            'state': ['exact'],
            'district': ['exact'],
            'pricing_unit': ['exact'],
            'is_available': ['exact'],
        }
