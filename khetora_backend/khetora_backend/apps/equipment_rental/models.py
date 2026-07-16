from django.conf import settings
from django.contrib.gis.db import models as gis_models
from django.db import models

from apps.core.models import SoftDeleteModel, TimeStampedModel


class EquipmentCategory(models.TextChoices):
    TRACTOR = 'tractor', 'Tractor'
    ROTAVATOR = 'rotavator', 'Rotavator'
    HARVESTER = 'harvester', 'Harvester'
    SEEDER = 'seeder', 'Seeder'
    SPRAYER = 'sprayer', 'Sprayer'
    CULTIVATOR = 'cultivator', 'Cultivator'
    LASER_LEVELLER = 'laser_leveller', 'Laser Leveller'
    THRESHER = 'thresher', 'Thresher'


class PricingUnit(models.TextChoices):
    PER_HOUR = 'per_hour', 'Per Hour'
    PER_ACRE = 'per_acre', 'Per Acre'
    PER_DAY = 'per_day', 'Per Day'


class EquipmentListing(TimeStampedModel, SoftDeleteModel):
    owner = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='equipment_listings')

    category = models.CharField(max_length=20, choices=EquipmentCategory.choices, db_index=True)
    brand_model = models.CharField(max_length=150, blank=True)
    title = models.CharField(max_length=200)
    description = models.TextField()

    price = models.DecimalField(max_digits=10, decimal_places=2)
    pricing_unit = models.CharField(max_length=10, choices=PricingUnit.choices, default=PricingUnit.PER_HOUR)

    village = models.CharField(max_length=100, db_index=True)
    district = models.CharField(max_length=100, db_index=True)
    state = models.CharField(max_length=100, db_index=True)
    location = gis_models.PointField(geography=True, null=True, blank=True)
    latitude = models.DecimalField(max_digits=9, decimal_places=6)
    longitude = models.DecimalField(max_digits=9, decimal_places=6)

    contact_phone = models.CharField(max_length=15)
    is_available = models.BooleanField(default=True, db_index=True)
    available_from = models.DateField(null=True, blank=True)
    available_to = models.DateField(null=True, blank=True)

    view_count = models.PositiveIntegerField(default=0)

    class Meta:
        db_table = 'equipment_listings'
        ordering = ['-created_at']
        indexes = [models.Index(fields=['category', 'district', 'state', 'is_active'])]

    def __str__(self):
        return f'{self.get_category_display()} - {self.title}'

    def save(self, *args, **kwargs):
        if self.latitude is not None and self.longitude is not None:
            from django.contrib.gis.geos import Point
            self.location = Point(float(self.longitude), float(self.latitude))
        super().save(*args, **kwargs)


def equipment_media_upload_path(instance, filename):
    return f'equipment/{instance.listing_id}/{filename}'


class EquipmentListingImage(TimeStampedModel):
    listing = models.ForeignKey(EquipmentListing, on_delete=models.CASCADE, related_name='images')
    image = models.ImageField(upload_to=equipment_media_upload_path)
    is_cover = models.BooleanField(default=False)
    order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        db_table = 'equipment_listing_images'
        ordering = ['order', 'created_at']
