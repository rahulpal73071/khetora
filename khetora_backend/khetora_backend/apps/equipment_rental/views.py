from django.contrib.gis.db.models.functions import Distance
from django.contrib.gis.geos import Point
from django.contrib.gis.measure import D
from django.db.models import F
from rest_framework import generics, permissions
from rest_framework.response import Response

from apps.core.permissions import IsOwnerOrReadOnly
from apps.notifications.services import notify_new_listing_to_interested_buyers

from .filters import EquipmentListingFilter
from .models import EquipmentListing
from .serializers import (EquipmentListingCreateSerializer,
                           EquipmentListingDetailSerializer,
                           EquipmentListingListSerializer)


class EquipmentListingListCreateView(generics.ListCreateAPIView):
    queryset = EquipmentListing.objects.filter(is_active=True).select_related('owner').prefetch_related('images')
    filterset_class = EquipmentListingFilter
    search_fields = ['title', 'description', 'brand_model', 'village', 'district']
    ordering_fields = ['created_at', 'price']
    permission_classes = [permissions.IsAuthenticated]

    def get_serializer_class(self):
        return EquipmentListingCreateSerializer if self.request.method == 'POST' else EquipmentListingListSerializer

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
        notify_new_listing_to_interested_buyers.delay(listing_type='equipment', listing_id=listing.id)


class EquipmentListingDetailView(generics.RetrieveUpdateDestroyAPIView):
    queryset = EquipmentListing.objects.select_related('owner').prefetch_related('images')
    serializer_class = EquipmentListingDetailSerializer
    permission_classes = [permissions.IsAuthenticated, IsOwnerOrReadOnly]

    def retrieve(self, request, *args, **kwargs):
        instance = self.get_object()
        EquipmentListing.objects.filter(pk=instance.pk).update(view_count=F('view_count') + 1)
        instance.refresh_from_db(fields=['view_count'])
        return Response(self.get_serializer(instance).data)

    def perform_destroy(self, instance):
        instance.soft_delete()


class MyEquipmentListingsView(generics.ListAPIView):
    serializer_class = EquipmentListingListSerializer

    def get_queryset(self):
        return EquipmentListing.objects.filter(owner=self.request.user).prefetch_related('images').order_by('-created_at')
