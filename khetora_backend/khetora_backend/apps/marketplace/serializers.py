from rest_framework import serializers

from .models import CropListing, CropListingImage


class CropListingImageSerializer(serializers.ModelSerializer):
    class Meta:
        model = CropListingImage
        fields = ['id', 'image', 'is_cover', 'order']


class CropListingListSerializer(serializers.ModelSerializer):
    cover_image = serializers.SerializerMethodField()
    seller_name = serializers.CharField(source='seller.full_name', read_only=True)
    distance_km = serializers.SerializerMethodField()

    class Meta:
        model = CropListing
        fields = [
            'id', 'crop_name', 'variety', 'quantity', 'quantity_unit',
            'expected_price_per_unit', 'harvest_date', 'village', 'district', 'state',
            'latitude', 'longitude', 'is_sold', 'cover_image', 'seller_name',
            'distance_km', 'created_at',
        ]

    def get_cover_image(self, obj):
        cover = obj.images.filter(is_cover=True).first() or obj.images.first()
        if cover:
            request = self.context.get('request')
            return request.build_absolute_uri(cover.image.url) if request else cover.image.url
        return None

    def get_distance_km(self, obj):
        return getattr(obj, 'distance_km', None)


class CropListingDetailSerializer(serializers.ModelSerializer):
    images = CropListingImageSerializer(many=True, read_only=True)
    seller_name = serializers.CharField(source='seller.full_name', read_only=True)
    seller_phone = serializers.CharField(source='seller.phone_number', read_only=True)

    class Meta:
        model = CropListing
        fields = [
            'id', 'seller', 'seller_name', 'seller_phone', 'crop_name', 'variety',
            'description', 'quantity', 'quantity_unit', 'expected_price_per_unit',
            'harvest_date', 'village', 'district', 'state', 'latitude', 'longitude',
            'is_sold', 'view_count', 'images', 'created_at', 'updated_at',
        ]
        read_only_fields = ['id', 'seller', 'seller_name', 'seller_phone', 'view_count', 'created_at', 'updated_at']


class CropListingCreateSerializer(serializers.ModelSerializer):
    uploaded_images = serializers.ListField(child=serializers.ImageField(), write_only=True, required=True)

    class Meta:
        model = CropListing
        fields = [
            'id', 'crop_name', 'variety', 'description', 'quantity', 'quantity_unit',
            'expected_price_per_unit', 'harvest_date', 'village', 'district', 'state',
            'latitude', 'longitude', 'uploaded_images',
        ]
        read_only_fields = ['id']

    def validate_quantity(self, value):
        if value <= 0:
            raise serializers.ValidationError('Quantity must be greater than zero.')
        return value

    def validate_uploaded_images(self, value):
        if len(value) == 0:
            raise serializers.ValidationError('At least one photo is required.')
        return value

    def create(self, validated_data):
        images = validated_data.pop('uploaded_images')
        validated_data['seller'] = self.context['request'].user
        listing = CropListing.objects.create(**validated_data)
        for index, image in enumerate(images):
            CropListingImage.objects.create(listing=listing, image=image, is_cover=(index == 0), order=index)
        return listing
