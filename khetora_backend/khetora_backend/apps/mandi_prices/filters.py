import django_filters as filters

from .models import MandiPrice


class MandiPriceFilter(filters.FilterSet):
    class Meta:
        model = MandiPrice
        fields = {
            'state': ['exact'],
            'district': ['exact'],
            'market': ['exact'],
            'commodity': ['exact', 'icontains'],
            'price_date': ['exact', 'gte', 'lte'],
        }
