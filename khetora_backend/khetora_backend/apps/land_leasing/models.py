from django.conf import settings
from django.contrib.gis.db import models as gis_models
from django.db import models

from apps.core.models import SoftDeleteModel, TimeStampedModel
from apps.core.validators import validate_image_file, validate_video_file


class IrrigationType(models.TextChoices):
    IRRIGATED = 'irrigated', 'Irrigated'
    RAINFED = 'rainfed', 'Rain-fed'
    PARTIALLY_IRRIGATED = 'partial', 'Partially Irrigated'


class WaterSource(models.TextChoices):
    BOREWELL = 'borewell', 'Borewell'
    CANAL = 'canal', 'Canal'
    RIVER = 'river', 'River'
    POND = 'pond', 'Pond / Tank'
    RAINWATER = 'rainwater', 'Rainwater Only'
    NONE = 'none', 'None'


class SoilType(models.TextChoices):
    ALLUVIAL = 'alluvial', 'Alluvial'
    BLACK = 'black', 'Black (Regur)'
    RED = 'red', 'Red'
    LATERITE = 'laterite', 'Laterite'
    SANDY = 'sandy', 'Sandy'
    LOAMY = 'loamy', 'Loamy'
    CLAY = 'clay', 'Clay'


class LeaseDurationUnit(models.TextChoices):
    MONTHS = 'months', 'Months'
    YEARS = 'years', 'Years'
    SEASON = 'season', 'Single Season'


class LandListing(TimeStampedModel, SoftDeleteModel):
    """A parcel of farmland offered for lease."""

    owner = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='land_listings')

    title = models.CharField(max_length=200)
    description = models.TextField()

    village = models.CharField(max_length=100, db_index=True)
    district = models.CharField(max_length=100, db_index=True)
    state = models.CharField(max_length=100, db_index=True)

    location = gis_models.PointField(geography=True, null=True, blank=True, help_text='GPS coordinates (longitude, latitude)')
    latitude = models.DecimalField(max_digits=9, decimal_places=6)
    longitude = models.DecimalField(max_digits=9, decimal_places=6)

    area_in_acres = models.DecimalField(max_digits=8, decimal_places=2)

    lease_duration_value = models.PositiveIntegerField()
    lease_duration_unit = models.CharField(max_length=10, choices=LeaseDurationUnit.choices, default=LeaseDurationUnit.YEARS)

    expected_rent_per_acre = models.DecimalField(max_digits=10, decimal_places=2)

    irrigation_type = models.CharField(max_length=20, choices=IrrigationType.choices)
    water_source = models.CharField(max_length=20, choices=WaterSource.choices)
    soil_type = models.CharField(max_length=20, choices=SoilType.choices)
    has_road_access = models.BooleanField(default=True)
    previous_crop = models.CharField(max_length=100, blank=True)

    view_count = models.PositiveIntegerField(default=0)
    is_leased = models.BooleanField(default=False, db_index=True)

    class Meta:
        db_table = 'land_listings'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['district', 'state', 'is_active']),
            models.Index(fields=['soil_type', 'irrigation_type']),
        ]

    def __str__(self):
        return f'{self.title} - {self.village}, {self.district} ({self.area_in_acres} acres)'

    def save(self, *args, **kwargs):
        if self.latitude is not None and self.longitude is not None:
            from django.contrib.gis.geos import Point
            self.location = Point(float(self.longitude), float(self.latitude))
        super().save(*args, **kwargs)


def land_media_upload_path(instance, filename):
    return f'land/{instance.listing_id}/{filename}'


class LandListingMedia(TimeStampedModel):
    class MediaType(models.TextChoices):
        IMAGE = 'image', 'Image'
        VIDEO = 'video', 'Video'

    listing = models.ForeignKey(LandListing, on_delete=models.CASCADE, related_name='media')
    media_type = models.CharField(max_length=10, choices=MediaType.choices, default=MediaType.IMAGE)
    file = models.FileField(upload_to=land_media_upload_path)
    is_cover = models.BooleanField(default=False)
    order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        db_table = 'land_listing_media'
        ordering = ['order', 'created_at']

    def clean(self):
        if self.media_type == self.MediaType.IMAGE:
            validate_image_file(self.file)
        else:
            validate_video_file(self.file)
