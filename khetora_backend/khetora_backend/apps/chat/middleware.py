"""JWT authentication for WebSocket connections.

Django Channels' built-in AuthMiddlewareStack relies on session cookies,
which a mobile app talking pure REST + WebSocket does not have. Instead the
Flutter client connects with `?token=<jwt_access_token>` and this middleware
resolves it to the corresponding authenticated user, mirroring
JWTAuthentication used on the REST side.
"""
from urllib.parse import parse_qs

from channels.db import database_sync_to_async
from channels.middleware import BaseMiddleware
from django.contrib.auth.models import AnonymousUser
from rest_framework_simplejwt.exceptions import InvalidToken
from rest_framework_simplejwt.tokens import AccessToken


@database_sync_to_async
def get_user_from_token(token):
    from django.contrib.auth import get_user_model
    User = get_user_model()
    try:
        validated_token = AccessToken(token)
        user = User.objects.get(pk=validated_token['user_id'])
        return user
    except (InvalidToken, User.DoesNotExist, KeyError):
        return AnonymousUser()


class JWTAuthMiddleware(BaseMiddleware):
    async def __call__(self, scope, receive, send):
        query_string = parse_qs(scope['query_string'].decode())
        token = query_string.get('token', [None])[0]
        scope['user'] = await get_user_from_token(token) if token else AnonymousUser()
        return await super().__call__(scope, receive, send)


def JWTAuthMiddlewareStack(inner):
    return JWTAuthMiddleware(inner)
