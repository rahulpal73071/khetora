from django.contrib.auth import get_user_model
from django.shortcuts import get_object_or_404
from rest_framework import generics, status
from rest_framework.response import Response
from rest_framework.views import APIView

from .models import Conversation, Message
from .serializers import (ConversationCreateSerializer, ConversationSerializer,
                           MessageSerializer)

User = get_user_model()


class ConversationListView(generics.ListAPIView):
    serializer_class = ConversationSerializer

    def get_queryset(self):
        return Conversation.objects.filter(participants=self.request.user).prefetch_related('participants', 'messages')


class ConversationCreateView(APIView):
    """POST /api/v1/chat/conversations/start/
    Finds an existing 1:1 conversation with the recipient (optionally scoped
    to a listing) or creates a new one, then returns it so the client can
    open the WebSocket connection."""

    def post(self, request):
        serializer = ConversationCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data

        recipient = get_object_or_404(User, pk=data['recipient_id'])
        if recipient == request.user:
            return Response({'detail': 'Cannot start a conversation with yourself.'}, status=status.HTTP_400_BAD_REQUEST)

        existing = Conversation.objects.filter(participants=request.user).filter(participants=recipient)
        if data.get('listing_type'):
            existing = existing.filter(listing_type=data['listing_type'], listing_id=data.get('listing_id'))
        conversation = existing.first()

        if not conversation:
            conversation = Conversation.objects.create(
                listing_type=data.get('listing_type', ''), listing_id=data.get('listing_id'),
            )
            conversation.participants.set([request.user, recipient])

        return Response(ConversationSerializer(conversation, context={'request': request}).data, status=status.HTTP_201_CREATED)


class MessageListView(generics.ListAPIView):
    """GET /api/v1/chat/conversations/<id>/messages/ - paginated message history."""
    serializer_class = MessageSerializer

    def get_queryset(self):
        conversation = get_object_or_404(Conversation, pk=self.kwargs['conversation_id'], participants=self.request.user)
        return conversation.messages.select_related('sender').order_by('-created_at')
