from rest_framework import generics

from .filters import MandiPriceFilter
from .models import MandiPrice
from .serializers import MandiPriceSerializer


class MandiPriceListView(generics.ListAPIView):
    """
    GET /api/v1/mandi-prices/?state=&district=&market=&commodity=&price_date=
    Today's prices by default; supports filtering by state/district/market/commodity/date.
    """
    queryset = MandiPrice.objects.all()
    serializer_class = MandiPriceSerializer
    filterset_class = MandiPriceFilter
    search_fields = ['commodity', 'market', 'variety']
    ordering_fields = ['price_date', 'modal_price', 'commodity']

    def get_queryset(self):
        qs = super().get_queryset()
        if not self.request.query_params.get('price_date') and not self.request.query_params.get('price_date__gte'):
            latest_date = qs.order_by('-price_date').values_list('price_date', flat=True).first()
            if latest_date:
                qs = qs.filter(price_date=latest_date)
        return qs
