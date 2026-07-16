from django.contrib import admin

from .models import Notification


@admin.register(Notification)
class NotificationAdmin(admin.ModelAdmin):
    list_display = ('title', 'recipient', 'notification_type', 'is_read', 'is_push_sent', 'created_at')
    list_filter = ('notification_type', 'is_read', 'is_push_sent')
    search_fields = ('title', 'recipient__phone_number')
