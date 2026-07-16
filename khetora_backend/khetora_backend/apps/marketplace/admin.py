from django.contrib import admin

from .models import CropListing, CropListingImage


class CropListingImageInline(admin.TabularInline):
    model = CropListingImage
    extra = 0


@admin.register(CropListing)
class CropListingAdmin(admin.ModelAdmin):
    list_display = ('crop_name', 'variety', 'seller', 'district', 'state', 'quantity', 'quantity_unit', 'expected_price_per_unit', 'is_sold', 'is_active')
    list_filter = ('state', 'district', 'quantity_unit', 'is_sold', 'is_active')
    search_fields = ('crop_name', 'variety', 'seller__phone_number')
    inlines = [CropListingImageInline]
    readonly_fields = ('view_count', 'created_at', 'updated_at')
