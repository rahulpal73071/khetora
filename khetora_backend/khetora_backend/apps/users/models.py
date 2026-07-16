from django.contrib.auth.models import AbstractUser
from django.db import models
from .managers import UserManager
from apps.core.models import TimeStampedModel
from apps.core.validators import validate_indian_phone_number


class UserType(models.TextChoices):
    FARMER = 'farmer', 'Farmer'
    LAND_OWNER = 'land_owner', 'Land Owner'
    EQUIPMENT_OWNER = 'equipment_owner', 'Equipment Owner'
    BUYER = 'buyer', 'Buyer'


class LanguagePreference(models.TextChoices):
    ENGLISH = 'en', 'English'
    HINDI = 'hi', 'हिन्दी'
    PUNJABI = 'pa', 'ਪੰਜਾਬੀ'


class User(AbstractUser, TimeStampedModel):
    """Custom user model. Phone number is the primary login identifier
    (OTP-based, via Firebase); username is kept only for Django admin compatibility."""

    phone_number = models.CharField(
        max_length=15, unique=True, db_index=True,
        validators=[validate_indian_phone_number],
        help_text='10-digit Indian mobile number without country code',
    )
    firebase_uid = models.CharField(max_length=128, unique=True, null=True, blank=True, db_index=True)
    is_phone_verified = models.BooleanField(default=False)

    full_name = models.CharField(max_length=150, blank=True)
    profile_photo = models.ImageField(upload_to='profiles/', null=True, blank=True)

    user_type = models.CharField(max_length=20, choices=UserType.choices, default=UserType.FARMER)
    village = models.CharField(max_length=100, blank=True)
    district = models.CharField(max_length=100, blank=True)
    state = models.CharField(max_length=100, blank=True)

    latitude = models.DecimalField(max_digits=9, decimal_places=6, null=True, blank=True)
    longitude = models.DecimalField(max_digits=9, decimal_places=6, null=True, blank=True)

    preferred_language = models.CharField(
        max_length=5, choices=LanguagePreference.choices, default=LanguagePreference.ENGLISH,
    )

    fcm_token = models.CharField(max_length=255, blank=True, null=True)

    USERNAME_FIELD = 'phone_number'
    REQUIRED_FIELDS = []
    objects = UserManager()

    class Meta:
        db_table = 'users'
        indexes = [
            models.Index(fields=['district', 'state']),
        ]

    def __str__(self):
        return f'{self.full_name or "Unnamed"} ({self.phone_number})'


class SavedListing(TimeStampedModel):
    """Generic saved/bookmarked listing across land, equipment and crop modules."""

    class ListingType(models.TextChoices):
        LAND = 'land', 'Land'
        EQUIPMENT = 'equipment', 'Equipment'
        CROP = 'crop', 'Crop'

    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='saved_listings')
    listing_type = models.CharField(max_length=20, choices=ListingType.choices)
    object_id = models.PositiveBigIntegerField()

    class Meta:
        db_table = 'saved_listings'
        unique_together = ('user', 'listing_type', 'object_id')
        indexes = [models.Index(fields=['listing_type', 'object_id'])]
