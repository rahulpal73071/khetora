from django.contrib import admin

from .models import LandListing, LandListingMedia


class LandListingMediaInline(admin.TabularInline):
    model = LandListingMedia
    extra = 0


@admin.register(LandListing)
class LandListingAdmin(admin.ModelAdmin):
    list_display = ('title', 'owner', 'village', 'district', 'state', 'area_in_acres', 'expected_rent_per_acre', 'is_leased', 'is_active', 'created_at')
    list_filter = ('state', 'district', 'irrigation_type', 'soil_type', 'is_leased', 'is_active')
    search_fields = ('title', 'village', 'district', 'owner__phone_number', 'owner__full_name')
    inlines = [LandListingMediaInline]
    readonly_fields = ('view_count', 'created_at', 'updated_at')
