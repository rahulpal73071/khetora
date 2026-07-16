from django.conf import settings
from django.db import models

from apps.core.models import TimeStampedModel


class Conversation(TimeStampedModel):
    """A 1:1 conversation, optionally scoped to a specific listing
    (e.g. a buyer messaging a land owner about a specific field)."""
    participants = models.ManyToManyField(settings.AUTH_USER_MODEL, related_name='conversations')

    listing_type = models.CharField(max_length=20, blank=True, help_text='land | equipment | crop')
    listing_id = models.PositiveBigIntegerField(null=True, blank=True)

    last_message_at = models.DateTimeField(null=True, blank=True, db_index=True)

    class Meta:
        db_table = 'chat_conversations'
        ordering = ['-last_message_at', '-created_at']

    def __str__(self):
        return f'Conversation #{self.pk}'


def chat_media_upload_path(instance, filename):
    return f'chat/{instance.conversation_id}/{filename}'


class Message(TimeStampedModel):
    class MessageType(models.TextChoices):
        TEXT = 'text', 'Text'
        IMAGE = 'image', 'Image'

    conversation = models.ForeignKey(Conversation, on_delete=models.CASCADE, related_name='messages')
    sender = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='sent_messages')
    message_type = models.CharField(max_length=10, choices=MessageType.choices, default=MessageType.TEXT)
    text = models.TextField(blank=True)
    image = models.ImageField(upload_to=chat_media_upload_path, null=True, blank=True)
    is_read = models.BooleanField(default=False)
    read_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = 'chat_messages'
        ordering = ['created_at']
        indexes = [models.Index(fields=['conversation', 'created_at'])]

    def __str__(self):
        return f'{self.sender_id}: {self.text[:30] if self.text else "[image]"}'
