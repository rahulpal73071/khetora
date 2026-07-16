from django.conf import settings
from django.contrib.gis.db import models as gis_models
from django.db import models

from apps.core.models import SoftDeleteModel, TimeStampedModel


class QuantityUnit(models.TextChoices):
    QUINTAL = 'quintal', 'Quintal'
    KG = 'kg', 'Kilogram'
    TONNE = 'tonne', 'Tonne'


class CropListing(TimeStampedModel, SoftDeleteModel):
    seller = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='crop_listings')

    crop_name = models.CharField(max_length=100, db_index=True)
    variety = models.CharField(max_length=100, blank=True)
    description = models.TextField(blank=True)

    quantity = models.DecimalField(max_digits=10, decimal_places=2)
    quantity_unit = models.CharField(max_length=10, choices=QuantityUnit.choices, default=QuantityUnit.QUINTAL)
    expected_price_per_unit = models.DecimalField(max_digits=10, decimal_places=2)
    harvest_date = models.DateField()

    village = models.CharField(max_length=100, db_index=True)
    district = models.CharField(max_length=100, db_index=True)
    state = models.CharField(max_length=100, db_index=True)
    location = gis_models.PointField(geography=True, null=True, blank=True)
    latitude = models.DecimalField(max_digits=9, decimal_places=6)
    longitude = models.DecimalField(max_digits=9, decimal_places=6)

    is_sold = models.BooleanField(default=False, db_index=True)
    view_count = models.PositiveIntegerField(default=0)

    class Meta:
        db_table = 'crop_listings'
        ordering = ['-created_at']
        indexes = [models.Index(fields=['crop_name', 'district', 'state', 'is_active'])]

    def __str__(self):
        return f'{self.crop_name} ({self.quantity} {self.quantity_unit}) - {self.seller}'

    def save(self, *args, **kwargs):
        if self.latitude is not None and self.longitude is not None:
            from django.contrib.gis.geos import Point
            self.location = Point(float(self.longitude), float(self.latitude))
        super().save(*args, **kwargs)


def crop_media_upload_path(instance, filename):
    return f'crops/{instance.listing_id}/{filename}'


class CropListingImage(TimeStampedModel):
    listing = models.ForeignKey(CropListing, on_delete=models.CASCADE, related_name='images')
    image = models.ImageField(upload_to=crop_media_upload_path)
    is_cover = models.BooleanField(default=False)
    order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        db_table = 'crop_listing_images'
        ordering = ['order', 'created_at']
