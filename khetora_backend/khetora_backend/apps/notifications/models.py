from django.conf import settings
from django.db import models

from apps.core.models import TimeStampedModel


class NotificationType(models.TextChoices):
    WEATHER_ALERT = 'weather_alert', 'Weather Alert'
    CHAT_MESSAGE = 'chat_message', 'Chat Message'
    LISTING_UPDATE = 'listing_update', 'Listing Update'
    NEW_BUYER_INTEREST = 'new_buyer', 'New Buyer Interest'
    NEW_LISTING_NEARBY = 'new_listing_nearby', 'New Listing Nearby'
    SYSTEM = 'system', 'System'


class Notification(TimeStampedModel):
    recipient = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='notifications')
    notification_type = models.CharField(max_length=30, choices=NotificationType.choices, db_index=True)
    title = models.CharField(max_length=200)
    body = models.TextField()
    data = models.JSONField(default=dict, blank=True, help_text='Deep-link payload, e.g. {"listing_type": "land", "listing_id": 42}')
    is_read = models.BooleanField(default=False, db_index=True)
    is_push_sent = models.BooleanField(default=False)

    class Meta:
        db_table = 'notifications'
        ordering = ['-created_at']
        indexes = [models.Index(fields=['recipient', 'is_read'])]

    def __str__(self):
        return f'{self.notification_type} -> {self.recipient} : {self.title}'
