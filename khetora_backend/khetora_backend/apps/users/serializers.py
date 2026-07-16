from django.utils.text import slugify
from rest_framework import serializers

from apps.core.validators import validate_indian_phone_number

from .models import SavedListing, User


class FirebaseLoginSerializer(serializers.Serializer):
    """Input: the Firebase ID token obtained client-side after OTP verification."""
    id_token = serializers.CharField()
    fcm_token = serializers.CharField(required=False, allow_blank=True)


class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = [
            'id', 'phone_number', 'full_name', 'profile_photo', 'user_type',
            'village', 'district', 'state', 'latitude', 'longitude',
            'preferred_language', 'is_phone_verified', 'created_at',
        ]
        read_only_fields = ['id', 'phone_number', 'is_phone_verified', 'created_at']


class UserProfileUpdateSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = [
            'full_name', 'profile_photo', 'user_type', 'village', 'district',
            'state', 'latitude', 'longitude', 'preferred_language',
        ]

    def validate_full_name(self, value):
        if len(value.strip()) < 2:
            raise serializers.ValidationError('Please enter your full name.')
        return value.strip()


class SavedListingSerializer(serializers.ModelSerializer):
    class Meta:
        model = SavedListing
        fields = ['id', 'listing_type', 'object_id', 'created_at']
        read_only_fields = ['id', 'created_at']

    def create(self, validated_data):
        validated_data['user'] = self.context['request'].user
        return super().create(validated_data)


class FCMTokenUpdateSerializer(serializers.Serializer):
    fcm_token = serializers.CharField()


class DevPhoneLoginSerializer(serializers.Serializer):
    """DEBUG-only: bypasses Firebase entirely for hardcoded test numbers."""
    phone_number = serializers.CharField()
    otp = serializers.CharField()