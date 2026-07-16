from django.contrib import admin

from .models import EquipmentListing, EquipmentListingImage


class EquipmentListingImageInline(admin.TabularInline):
    model = EquipmentListingImage
    extra = 0


@admin.register(EquipmentListing)
class EquipmentListingAdmin(admin.ModelAdmin):
    list_display = ('title', 'category', 'owner', 'district', 'state', 'price', 'pricing_unit', 'is_available', 'is_active')
    list_filter = ('category', 'state', 'district', 'pricing_unit', 'is_available', 'is_active')
    search_fields = ('title', 'brand_model', 'owner__phone_number')
    inlines = [EquipmentListingImageInline]
    readonly_fields = ('view_count', 'created_at', 'updated_at')
