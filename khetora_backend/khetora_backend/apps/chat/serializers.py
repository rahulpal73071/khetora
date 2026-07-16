from rest_framework import serializers

from apps.users.serializers import UserSerializer

from .models import Conversation, Message


class MessageSerializer(serializers.ModelSerializer):
    sender_name = serializers.CharField(source='sender.full_name', read_only=True)

    class Meta:
        model = Message
        fields = ['id', 'conversation', 'sender', 'sender_name', 'message_type', 'text', 'image', 'is_read', 'read_at', 'created_at']
        read_only_fields = ['id', 'sender', 'sender_name', 'is_read', 'read_at', 'created_at']


class ConversationSerializer(serializers.ModelSerializer):
    other_participant = serializers.SerializerMethodField()
    last_message = serializers.SerializerMethodField()
    unread_count = serializers.SerializerMethodField()

    class Meta:
        model = Conversation
        fields = ['id', 'listing_type', 'listing_id', 'other_participant', 'last_message', 'unread_count', 'last_message_at', 'created_at']

    def get_other_participant(self, obj):
        request_user = self.context['request'].user
        other = obj.participants.exclude(pk=request_user.pk).first()
        return UserSerializer(other).data if other else None

    def get_last_message(self, obj):
        msg = obj.messages.order_by('-created_at').first()
        return MessageSerializer(msg).data if msg else None

    def get_unread_count(self, obj):
        request_user = self.context['request'].user
        return obj.messages.filter(is_read=False).exclude(sender=request_user).count()


class ConversationCreateSerializer(serializers.Serializer):
    recipient_id = serializers.IntegerField()
    listing_type = serializers.ChoiceField(choices=['land', 'equipment', 'crop'], required=False, allow_blank=True)
    listing_id = serializers.IntegerField(required=False, allow_null=True)
