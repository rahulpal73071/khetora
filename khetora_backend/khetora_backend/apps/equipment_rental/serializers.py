from rest_framework import serializers

from .models import EquipmentListing, EquipmentListingImage


class EquipmentListingImageSerializer(serializers.ModelSerializer):
    class Meta:
        model = EquipmentListingImage
        fields = ['id', 'image', 'is_cover', 'order']


class EquipmentListingListSerializer(serializers.ModelSerializer):
    cover_image = serializers.SerializerMethodField()
    owner_name = serializers.CharField(source='owner.full_name', read_only=True)
    category_display = serializers.CharField(source='get_category_display', read_only=True)
    distance_km = serializers.SerializerMethodField()

    class Meta:
        model = EquipmentListing
        fields = [
            'id', 'category', 'category_display', 'title', 'price', 'pricing_unit',
            'village', 'district', 'state', 'latitude', 'longitude', 'is_available',
            'cover_image', 'owner_name', 'distance_km', 'created_at',
        ]

    def get_cover_image(self, obj):
        cover = obj.images.filter(is_cover=True).first() or obj.images.first()
        if cover:
            request = self.context.get('request')
            return request.build_absolute_uri(cover.image.url) if request else cover.image.url
        return None

    def get_distance_km(self, obj):
        return getattr(obj, 'distance_km', None)


class EquipmentListingDetailSerializer(serializers.ModelSerializer):
    images = EquipmentListingImageSerializer(many=True, read_only=True)
    owner_name = serializers.CharField(source='owner.full_name', read_only=True)

    class Meta:
        model = EquipmentListing
        fields = [
            'id', 'owner', 'owner_name', 'category', 'brand_model', 'title', 'description',
            'price', 'pricing_unit', 'village', 'district', 'state', 'latitude', 'longitude',
            'contact_phone', 'is_available', 'available_from', 'available_to',
            'view_count', 'images', 'created_at', 'updated_at',
        ]
        read_only_fields = ['id', 'owner', 'owner_name', 'view_count', 'created_at', 'updated_at']


class EquipmentListingCreateSerializer(serializers.ModelSerializer):
    uploaded_images = serializers.ListField(child=serializers.ImageField(), write_only=True, required=True)

    class Meta:
        model = EquipmentListing
        fields = [
            'id', 'category', 'brand_model', 'title', 'description', 'price', 'pricing_unit',
            'village', 'district', 'state', 'latitude', 'longitude', 'contact_phone',
            'available_from', 'available_to', 'uploaded_images',
        ]
        read_only_fields = ['id']

    def validate_price(self, value):
        if value <= 0:
            raise serializers.ValidationError('Price must be greater than zero.')
        return value

    def validate_uploaded_images(self, value):
        if len(value) == 0:
            raise serializers.ValidationError('At least one photo is required.')
        return value

    def create(self, validated_data):
        images = validated_data.pop('uploaded_images')
        validated_data['owner'] = self.context['request'].user
        listing = EquipmentListing.objects.create(**validated_data)
        for index, image in enumerate(images):
            EquipmentListingImage.objects.create(listing=listing, image=image, is_cover=(index == 0), order=index)
        return listing
