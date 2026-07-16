import logging

from django.contrib.auth import get_user_model
from django.utils.crypto import get_random_string
from rest_framework import generics, permissions, status
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework_simplejwt.tokens import RefreshToken

from .firebase_auth import FirebaseTokenError, verify_firebase_id_token
from .models import SavedListing
from .serializers import (FCMTokenUpdateSerializer, FirebaseLoginSerializer,
                           SavedListingSerializer, UserProfileUpdateSerializer,
                           UserSerializer)


from django.conf import settings

from .serializers import DevPhoneLoginSerializer  # add to existing serializer import line


logger = logging.getLogger('khetora')
User = get_user_model()


# Hardcoded test numbers -> fixed OTP. DEBUG-only, never active in production.
DEV_TEST_PHONE_OTPS = {
    '7307185487': '123456',
    '9999999999': '123456',
    '8888888888': '123456',
}


class DevPhoneLoginView(APIView):
    """
    POST /api/v1/auth/dev-login/
    DEBUG-ONLY bypass: skips Firebase entirely for hardcoded test phone
    numbers + a fixed OTP, for local testing without SMS/network dependency.
    Returns 403 outright if DEBUG is False, so this can never work in production
    even if someone forgets to remove the route.
    """
    permission_classes = [permissions.AllowAny]

    def post(self, request):
        if not settings.DEBUG:
            return Response({'detail': 'Not available.'}, status=status.HTTP_403_FORBIDDEN)

        serializer = DevPhoneLoginSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        phone_number = serializer.validated_data['phone_number']
        otp = serializer.validated_data['otp']

        expected_otp = DEV_TEST_PHONE_OTPS.get(phone_number)
        if expected_otp is None or otp != expected_otp:
            return Response({'detail': 'Invalid test phone number or OTP.'}, status=status.HTTP_401_UNAUTHORIZED)

        user = User.objects.filter(phone_number=phone_number).first()
        created = False
        if user is None:
            user = User.objects.create(
                username=f'dev_{phone_number}',
                phone_number=phone_number,
                firebase_uid=f'dev-{phone_number}',
                is_phone_verified=True,
            )
            created = True
        elif not user.is_phone_verified:
            user.is_phone_verified = True
            user.save(update_fields=['is_phone_verified'])

        refresh = RefreshToken.for_user(user)
        return Response({
            'is_new_user': created,
            'access': str(refresh.access_token),
            'refresh': str(refresh),
            'user': UserSerializer(user).data,
        }, status=status.HTTP_200_OK)

class FirebaseLoginView(APIView):
    """
    POST /api/v1/auth/login/
    Verifies a Firebase phone-auth ID token (issued after the user completes
    OTP entry in the Flutter app) and returns/creates the matching user plus
    a fresh pair of JWT access/refresh tokens for use against this API.
    """
    permission_classes = [permissions.AllowAny]
    throttle_scope = 'otp_verify'

    def post(self, request):
        logger.info("STEP 1: Request received")

        serializer = FirebaseLoginSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        logger.info("STEP 2: Serializer validated")

        try:
            logger.info("STEP 3: Verifying Firebase token")
            decoded = verify_firebase_id_token(serializer.validated_data['id_token'])
            logger.info("STEP 4: Firebase token verified")
        except FirebaseTokenError as exc:
            logger.exception("Firebase verification failed")
        return Response(
            {"detail": str(exc)},
            status=status.HTTP_401_UNAUTHORIZED,
        )

        logger.info("STEP 5: Creating user")

        firebase_uid = decoded["uid"]
        phone_number = decoded["phone_number"].replace("+91", "").replace("+", "")

        user, created = User.objects.get_or_create(
            firebase_uid=firebase_uid,
            defaults={
                "username": f"user_{get_random_string(12)}",
                "phone_number": phone_number,
                "is_phone_verified": True,
        },
    )

        logger.info("STEP 6: User created/fetched")

        refresh = RefreshToken.for_user(user)

        logger.info("STEP 7: Returning response")

        return Response({
            "is_new_user": created,
            "access": str(refresh.access_token),
            "refresh": str(refresh),
            "user": UserSerializer(user).data,
        })


class LogoutView(APIView):
    """POST /api/v1/auth/logout/ - blacklists the supplied refresh token."""

    def post(self, request):
        try:
            token = RefreshToken(request.data['refresh'])
            token.blacklist()
        except Exception:
            pass
        return Response({'detail': 'Logged out successfully.'}, status=status.HTTP_200_OK)


class MeView(generics.RetrieveUpdateAPIView):
    """GET/PATCH /api/v1/auth/me/ - current user's own profile."""
    serializer_class = UserSerializer

    def get_object(self):
        return self.request.user

    def get_serializer_class(self):
        if self.request.method in ('PATCH', 'PUT'):
            return UserProfileUpdateSerializer
        return UserSerializer


class UpdateFCMTokenView(APIView):
    """POST /api/v1/auth/fcm-token/ - refresh the device's push notification token."""

    def post(self, request):
        serializer = FCMTokenUpdateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        request.user.fcm_token = serializer.validated_data['fcm_token']
        request.user.save(update_fields=['fcm_token'])
        return Response({'detail': 'FCM token updated.'})


class SavedListingListCreateView(generics.ListCreateAPIView):
    serializer_class = SavedListingSerializer

    def get_queryset(self):
        qs = SavedListing.objects.filter(user=self.request.user)
        listing_type = self.request.query_params.get('listing_type')
        if listing_type:
            qs = qs.filter(listing_type=listing_type)
        return qs.order_by('-created_at')


class SavedListingDeleteView(generics.DestroyAPIView):
    serializer_class = SavedListingSerializer

    def get_queryset(self):
        return SavedListing.objects.filter(user=self.request.user)
