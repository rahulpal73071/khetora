from rest_framework import permissions


class IsOwnerOrReadOnly(permissions.BasePermission):
    """Anyone authenticated can read; only the listing owner can write/delete."""

    def has_object_permission(self, request, view, obj):
        if request.method in permissions.SAFE_METHODS:
            return True
        owner = getattr(obj, 'owner', None) or getattr(obj, 'user', None) or getattr(obj, 'seller', None)
        return owner == request.user


class IsVerifiedUser(permissions.BasePermission):
    """Requires the user to have completed OTP phone verification."""

    message = 'Please verify your phone number before performing this action.'

    def has_permission(self, request, view):
        return bool(request.user and request.user.is_authenticated and request.user.is_phone_verified)
