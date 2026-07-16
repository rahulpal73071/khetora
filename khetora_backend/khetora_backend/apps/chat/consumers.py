import json

from channels.db import database_sync_to_async
from channels.generic.websocket import AsyncWebsocketConsumer
from django.utils import timezone

from apps.notifications.services import create_and_push_notification
from apps.notifications.models import NotificationType

from .models import Conversation, Message


class ChatConsumer(AsyncWebsocketConsumer):
    """
    Realtime 1:1 chat over WebSocket.

    Client -> Server event shapes:
      {"type": "message", "text": "hello", "image_url": null}
      {"type": "typing", "is_typing": true}
      {"type": "read", "message_ids": [1,2,3]}

    Server -> Client event shapes:
      {"type": "message", "message": {...}}
      {"type": "typing", "user_id": 5, "is_typing": true}
      {"type": "read_receipt", "message_ids": [1,2,3], "reader_id": 5}
    """

    async def connect(self):
        self.user = self.scope['user']
        self.conversation_id = self.scope['url_route']['kwargs']['conversation_id']
        self.room_group_name = f'chat_{self.conversation_id}'

        if not self.user or not self.user.is_authenticated:
            await self.close(code=4001)
            return

        is_participant = await self.is_conversation_participant()
        if not is_participant:
            await self.close(code=4003)
            return

        await self.channel_layer.group_add(self.room_group_name, self.channel_name)
        await self.accept()

    async def disconnect(self, close_code):
        if hasattr(self, 'room_group_name'):
            await self.channel_layer.group_discard(self.room_group_name, self.channel_name)

    async def receive(self, text_data):
        payload = json.loads(text_data)
        event_type = payload.get('type')

        if event_type == 'message':
            message = await self.save_message(payload.get('text', ''))
            await self.channel_layer.group_send(self.room_group_name, {
                'type': 'chat_message_event',
                'message': message,
            })
            await self.notify_recipient(message)

        elif event_type == 'typing':
            await self.channel_layer.group_send(self.room_group_name, {
                'type': 'typing_event',
                'user_id': self.user.id,
                'is_typing': payload.get('is_typing', False),
            })

        elif event_type == 'read':
            message_ids = payload.get('message_ids', [])
            await self.mark_messages_read(message_ids)
            await self.channel_layer.group_send(self.room_group_name, {
                'type': 'read_receipt_event',
                'message_ids': message_ids,
                'reader_id': self.user.id,
            })

    async def chat_message_event(self, event):
        await self.send(text_data=json.dumps({'type': 'message', 'message': event['message']}))

    async def typing_event(self, event):
        if event['user_id'] != self.user.id:
            await self.send(text_data=json.dumps({
                'type': 'typing', 'user_id': event['user_id'], 'is_typing': event['is_typing'],
            }))

    async def read_receipt_event(self, event):
        await self.send(text_data=json.dumps({
            'type': 'read_receipt', 'message_ids': event['message_ids'], 'reader_id': event['reader_id'],
        }))

    @database_sync_to_async
    def is_conversation_participant(self):
        return Conversation.objects.filter(pk=self.conversation_id, participants=self.user).exists()

    @database_sync_to_async
    def save_message(self, text):
        conversation = Conversation.objects.get(pk=self.conversation_id)
        message = Message.objects.create(conversation=conversation, sender=self.user, text=text)
        conversation.last_message_at = timezone.now()
        conversation.save(update_fields=['last_message_at'])
        return {
            'id': message.id,
            'conversation_id': conversation.id,
            'sender_id': self.user.id,
            'sender_name': self.user.full_name,
            'text': message.text,
            'message_type': message.message_type,
            'created_at': message.created_at.isoformat(),
        }

    @database_sync_to_async
    def mark_messages_read(self, message_ids):
        Message.objects.filter(id__in=message_ids, conversation_id=self.conversation_id).exclude(
            sender=self.user
        ).update(is_read=True, read_at=timezone.now())

    @database_sync_to_async
    def get_other_participant(self):
        conversation = Conversation.objects.get(pk=self.conversation_id)
        return conversation.participants.exclude(pk=self.user.id).first()

    async def notify_recipient(self, message):
        recipient = await self.get_other_participant()
        if recipient:
            await database_sync_to_async(create_and_push_notification)(
                user=recipient,
                notification_type=NotificationType.CHAT_MESSAGE,
                title=f'New message from {self.user.full_name or "a user"}',
                body=message['text'][:100],
                data={'conversation_id': self.conversation_id},
            )
