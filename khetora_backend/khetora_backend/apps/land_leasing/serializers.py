from rest_framework import serializers

from .models import LandListing, LandListingMedia


class LandListingMediaSerializer(serializers.ModelSerializer):
    class Meta:
        model = LandListingMedia
        fields = ['id', 'media_type', 'file', 'is_cover', 'order']
        read_only_fields = ['id']


class LandListingListSerializer(serializers.ModelSerializer):
    """Lightweight serializer for list/search views - avoids sending full description."""
    cover_image = serializers.SerializerMethodField()
    owner_name = serializers.CharField(source='owner.full_name', read_only=True)
    distance_km = serializers.SerializerMethodField()

    class Meta:
        model = LandListing
        fields = [
            'id', 'title', 'village', 'district', 'state', 'latitude', 'longitude',
            'area_in_acres', 'expected_rent_per_acre', 'lease_duration_value',
            'lease_duration_unit', 'irrigation_type', 'soil_type', 'is_leased',
            'cover_image', 'owner_name', 'distance_km', 'created_at',
        ]

    def get_cover_image(self, obj):
        cover = obj.media.filter(is_cover=True, media_type='image').first() or obj.media.filter(media_type='image').first()
        if cover:
            request = self.context.get('request')
            return request.build_absolute_uri(cover.file.url) if request else cover.file.url
        return None

    def get_distance_km(self, obj):
        return getattr(obj, 'distance_km', None)


class LandListingDetailSerializer(serializers.ModelSerializer):
    media = LandListingMediaSerializer(many=True, read_only=True)
    owner_name = serializers.CharField(source='owner.full_name', read_only=True)
    owner_phone = serializers.CharField(source='owner.phone_number', read_only=True)

    class Meta:
        model = LandListing
        fields = [
            'id', 'owner', 'owner_name', 'owner_phone', 'title', 'description',
            'village', 'district', 'state', 'latitude', 'longitude',
            'area_in_acres', 'lease_duration_value', 'lease_duration_unit',
            'expected_rent_per_acre', 'irrigation_type', 'water_source', 'soil_type',
            'has_road_access', 'previous_crop', 'is_leased', 'view_count',
            'media', 'created_at', 'updated_at',
        ]
        read_only_fields = ['id', 'owner', 'owner_name', 'owner_phone', 'view_count', 'created_at', 'updated_at']


class LandListingCreateSerializer(serializers.ModelSerializer):
    uploaded_images = serializers.ListField(
        child=serializers.ImageField(), write_only=True, required=False,
    )
    uploaded_videos = serializers.ListField(
        child=serializers.FileField(), write_only=True, required=False,
    )

    class Meta:
        model = LandListing
        fields = [
            'id', 'title', 'description', 'village', 'district', 'state',
            'latitude', 'longitude', 'area_in_acres', 'lease_duration_value',
            'lease_duration_unit', 'expected_rent_per_acre', 'irrigation_type',
            'water_source', 'soil_type', 'has_road_access', 'previous_crop',
            'uploaded_images', 'uploaded_videos',
        ]
        read_only_fields = ['id']

    def validate_area_in_acres(self, value):
        if value <= 0:
            raise serializers.ValidationError('Area must be greater than zero.')
        return value

    def validate_expected_rent_per_acre(self, value):
        if value <= 0:
            raise serializers.ValidationError('Expected rent must be greater than zero.')
        return value

    def create(self, validated_data):
        images = validated_data.pop('uploaded_images', [])
        videos = validated_data.pop('uploaded_videos', [])
        validated_data['owner'] = self.context['request'].user

        listing = LandListing.objects.create(**validated_data)

        for index, image in enumerate(images):
            LandListingMedia.objects.create(
                listing=listing, media_type=LandListingMedia.MediaType.IMAGE,
                file=image, is_cover=(index == 0), order=index,
            )
        for index, video in enumerate(videos):
            LandListingMedia.objects.create(
                listing=listing, media_type=LandListingMedia.MediaType.VIDEO,
                file=video, order=index,
            )
        return listing
