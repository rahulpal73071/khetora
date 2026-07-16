from django.contrib import admin
from django.contrib.auth.admin import UserAdmin as DjangoUserAdmin

from .models import SavedListing, User


@admin.register(User)
class UserAdmin(DjangoUserAdmin):
    list_display = ('phone_number', 'full_name', 'user_type', 'district', 'state', 'is_phone_verified', 'is_active', 'created_at')
    list_filter = ('user_type', 'is_phone_verified', 'is_active', 'state', 'preferred_language')
    search_fields = ('phone_number', 'full_name', 'village', 'district')
    ordering = ('-created_at',)
    fieldsets = (
        (None, {'fields': ('phone_number', 'password', 'firebase_uid')}),
        ('Profile', {'fields': ('full_name', 'profile_photo', 'user_type', 'village', 'district', 'state', 'latitude', 'longitude', 'preferred_language')}),
        ('Status', {'fields': ('is_phone_verified', 'is_active', 'is_staff', 'is_superuser', 'groups', 'user_permissions')}),
        ('Important dates', {'fields': ('last_login', 'created_at', 'updated_at')}),
    )
    readonly_fields = ('created_at', 'updated_at')


@admin.register(SavedListing)
class SavedListingAdmin(admin.ModelAdmin):
    list_display = ('user', 'listing_type', 'object_id', 'created_at')
    list_filter = ('listing_type',)
