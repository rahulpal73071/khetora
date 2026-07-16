import logging

import firebase_admin
from celery import shared_task
from django.contrib.auth import get_user_model
from firebase_admin import messaging

from apps.users.firebase_auth import get_firebase_app

from .models import Notification, NotificationType

logger = logging.getLogger('khetora')
User = get_user_model()


def send_push_notification(user, title: str, body: str, data: dict | None = None) -> bool:
    """Sends a single FCM push notification to a user's registered device.
    Returns True on success, False if the user has no token or FCM rejects it
    (e.g. stale/uninstalled token) - callers should not treat False as fatal."""
    if not user.fcm_token:
        return False

    try:
        get_firebase_app()
        message = messaging.Message(
            notification=messaging.Notification(title=title, body=body),
            data={k: str(v) for k, v in (data or {}).items()},
            token=user.fcm_token,
            android=messaging.AndroidConfig(priority='high'),
        )
        messaging.send(message)
        return True
    except Exception as exc:
        logger.warning('FCM push failed for user %s: %s', user.id, exc)
        return False


def create_and_push_notification(user, notification_type: str, title: str, body: str, data: dict | None = None) -> Notification:
    notification = Notification.objects.create(
        recipient=user, notification_type=notification_type, title=title, body=body, data=data or {},
    )
    sent = send_push_notification(user, title, body, data)
    if sent:
        notification.is_push_sent = True
        notification.save(update_fields=['is_push_sent'])
    return notification


@shared_task
def notify_new_listing_to_interested_buyers(listing_type: str, listing_id: int):
    """Background fan-out: notifies users in the same district who have
    previously saved/browsed listings of this type. Kept intentionally
    conservative (district-scoped) to avoid notification fatigue."""
    model_map = {
        'land': ('apps.land_leasing.models', 'LandListing', 'New Farmland Available', 'village'),
        'equipment': ('apps.equipment_rental.models', 'EquipmentListing', 'New Equipment for Rent', 'village'),
        'crop': ('apps.marketplace.models', 'CropListing', 'New Crop Listed', 'crop_name'),
    }
    if listing_type not in model_map:
        return

    from importlib import import_module
    module_path, model_name, title_prefix, name_field = model_map[listing_type]
    model = getattr(import_module(module_path), model_name)

    try:
        listing = model.objects.get(pk=listing_id)
    except model.DoesNotExist:
        return

    interested_users = User.objects.filter(district=listing.district, is_phone_verified=True).exclude(
        pk=getattr(listing, 'owner_id', None) or getattr(listing, 'seller_id', None)
    )[:200]

    for user in interested_users:
        create_and_push_notification(
            user=user,
            notification_type=NotificationType.NEW_LISTING_NEARBY,
            title=title_prefix,
            body=f'{getattr(listing, name_field)} listed near {listing.village}, {listing.district}',
            data={'listing_type': listing_type, 'listing_id': listing.id},
        )


@shared_task
def send_weather_alert_task(user_id: int, alert_title: str, alert_body: str):
    try:
        user = User.objects.get(pk=user_id)
    except User.DoesNotExist:
        return
    create_and_push_notification(
        user=user, notification_type=NotificationType.WEATHER_ALERT,
        title=alert_title, body=alert_body,
    )
