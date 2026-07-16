import logging

import firebase_admin
from django.conf import settings
from firebase_admin import auth as firebase_auth_module
from firebase_admin import credentials

logger = logging.getLogger('khetora')

_firebase_app = None


def get_firebase_app():
    """Lazily initializes the Firebase Admin SDK exactly once per process."""
    global _firebase_app
    if _firebase_app is None:
        cred = credentials.Certificate(settings.FIREBASE_CREDENTIALS_PATH)
        _firebase_app = firebase_admin.initialize_app(cred)
    return _firebase_app


class FirebaseTokenError(Exception):
    pass


def verify_firebase_id_token(id_token: str) -> dict:
    """Verifies the Firebase phone-auth ID token produced client-side by the
    Flutter app after OTP entry. Returns the decoded token containing at
    minimum `uid` and `phone_number`. Raises FirebaseTokenError on failure."""
    get_firebase_app()
    try:
        decoded = firebase_auth_module.verify_id_token(id_token)
    except Exception as exc:  # firebase raises several distinct exception types
        logger.warning('Firebase token verification failed: %s', exc)
        raise FirebaseTokenError('Invalid or expired verification token.') from exc

    if not decoded.get('phone_number'):
        raise FirebaseTokenError('Token does not contain a verified phone number.')

    return decoded
