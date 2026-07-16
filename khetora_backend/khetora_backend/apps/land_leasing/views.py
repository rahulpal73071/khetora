from django.contrib.gis.db.models.functions import Distance
from django.contrib.gis.geos import Point
from django.contrib.gis.measure import D
from django.db.models import F
from django.shortcuts import get_object_or_404
from rest_framework import generics, permissions
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.core.permissions import IsOwnerOrReadOnly
from apps.notifications.services import notify_new_listing_to_interested_buyers

from .filters import LandListingFilter
from .models import LandListing
from .serializers import (LandListingCreateSerializer,
                           LandListingDetailSerializer,
                           LandListingListSerializer)


class LandListingListCreateView(generics.ListCreateAPIView):
    """
    GET  /api/v1/land-leasing/listings/           - search + filter land listings
    POST /api/v1/land-leasing/listings/            - create a new land listing (multipart, with photos/videos)
    """
    queryset = LandListing.objects.filter(is_active=True).select_related('owner').prefetch_related('media')
    filterset_class = LandListingFilter
    search_fields = ['title', 'description', 'village', 'district', 'previous_crop']
    ordering_fields = ['created_at', 'expected_rent_per_acre', 'area_in_acres']
    permission_classes = [permissions.IsAuthenticated]

    def get_serializer_class(self):
        return LandListingCreateSerializer if self.request.method == 'POST' else LandListingListSerializer

    def get_serializer_context(self):
        return {'request': self.request}

    def get_queryset(self):
        qs = super().get_queryset()
        lat = self.request.query_params.get('lat')
        lng = self.request.query_params.get('lng')
        radius_km = self.request.query_params.get('radius_km', 25)
        if lat and lng:
            user_point = Point(float(lng), float(lat), srid=4326)
            qs = qs.filter(location__distance_lte=(user_point, D(km=float(radius_km))))
            qs = qs.annotate(distance=Distance('location', user_point)).order_by('distance')
        return qs

    def perform_create(self, serializer):
        listing = serializer.save()
        notify_new_listing_to_interested_buyers.delay(listing_type='land', listing_id=listing.id)


class LandListingDetailView(generics.RetrieveUpdateDestroyAPIView):
    """
    GET/PATCH/DELETE /api/v1/land-leasing/listings/<id>/
    """
    queryset = LandListing.objects.select_related('owner').prefetch_related('media')
    serializer_class = LandListingDetailSerializer
    permission_classes = [permissions.IsAuthenticated, IsOwnerOrReadOnly]

    def retrieve(self, request, *args, **kwargs):
        instance = self.get_object()
        LandListing.objects.filter(pk=instance.pk).update(view_count=F('view_count') + 1)
        instance.refresh_from_db(fields=['view_count'])
        serializer = self.get_serializer(instance)
        return Response(serializer.data)

    def perform_destroy(self, instance):
        instance.soft_delete()


class MyLandListingsView(generics.ListAPIView):
    """GET /api/v1/land-leasing/my-listings/ - listings owned by the current user."""
    serializer_class = LandListingListSerializer

    def get_queryset(self):
        return LandListing.objects.filter(owner=self.request.user).prefetch_related('media').order_by('-created_at')


class MarkLandListingLeasedView(APIView):
    """POST /api/v1/land-leasing/listings/<id>/mark-leased/ - owner marks listing as leased out."""

    def post(self, request, pk):
        listing = get_object_or_404(LandListing, pk=pk, owner=request.user)
        listing.is_leased = True
        listing.save(update_fields=['is_leased'])
        return Response({'detail': 'Listing marked as leased.'})
