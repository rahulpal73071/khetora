from django.contrib.gis.db.models.functions import Distance
from django.contrib.gis.geos import Point
from django.contrib.gis.measure import D
from django.db.models import F
from rest_framework import generics, permissions
from rest_framework.response import Response

from apps.core.permissions import IsOwnerOrReadOnly
from apps.notifications.services import notify_new_listing_to_interested_buyers

from .filters import CropListingFilter
from .models import CropListing
from .serializers import (CropListingCreateSerializer,
                           CropListingDetailSerializer,
                           CropListingListSerializer)


class CropListingListCreateView(generics.ListCreateAPIView):
    queryset = CropListing.objects.filter(is_active=True).select_related('seller').prefetch_related('images')
    filterset_class = CropListingFilter
    search_fields = ['crop_name', 'variety', 'description', 'village', 'district']
    ordering_fields = ['created_at', 'expected_price_per_unit', 'harvest_date']
    permission_classes = [permissions.IsAuthenticated]

    def get_serializer_class(self):
        return CropListingCreateSerializer if self.request.method == 'POST' else CropListingListSerializer

    def get_serializer_context(self):
        return {'request': self.request}

    def get_queryset(self):
        qs = super().get_queryset()
        lat, lng = self.request.query_params.get('lat'), self.request.query_params.get('lng')
        radius_km = self.request.query_params.get('radius_km', 25)
        if lat and lng:
            point = Point(float(lng), float(lat), srid=4326)
            qs = qs.filter(location__distance_lte=(point, D(km=float(radius_km))))
            qs = qs.annotate(distance=Distance('location', point)).order_by('distance')
        return qs

    def perform_create(self, serializer):
        listing = serializer.save()
        notify_new_listing_to_interested_buyers.delay(listing_type='crop', listing_id=listing.id)


class CropListingDetailView(generics.RetrieveUpdateDestroyAPIView):
    queryset = CropListing.objects.select_related('seller').prefetch_related('images')
    serializer_class = CropListingDetailSerializer
    permission_classes = [permissions.IsAuthenticated, IsOwnerOrReadOnly]

    def retrieve(self, request, *args, **kwargs):
        instance = self.get_object()
        CropListing.objects.filter(pk=instance.pk).update(view_count=F('view_count') + 1)
        instance.refresh_from_db(fields=['view_count'])
        return Response(self.get_serializer(instance).data)

    def perform_destroy(self, instance):
        instance.soft_delete()


class MyCropListingsView(generics.ListAPIView):
    serializer_class = CropListingListSerializer

    def get_queryset(self):
        return CropListing.objects.filter(seller=self.request.user).prefetch_related('images').order_by('-created_at')
