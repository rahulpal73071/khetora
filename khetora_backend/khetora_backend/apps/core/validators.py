import os

from django.core.exceptions import ValidationError

ALLOWED_IMAGE_EXTENSIONS = {'.jpg', '.jpeg', '.png', '.webp'}
ALLOWED_VIDEO_EXTENSIONS = {'.mp4', '.mov', '.m4v'}
MAX_IMAGE_SIZE_BYTES = 8 * 1024 * 1024   # 8 MB
MAX_VIDEO_SIZE_BYTES = 50 * 1024 * 1024  # 50 MB


def validate_image_file(file_obj):
    ext = os.path.splitext(file_obj.name)[1].lower()
    if ext not in ALLOWED_IMAGE_EXTENSIONS:
        raise ValidationError(f'Unsupported image type "{ext}". Allowed: {", ".join(ALLOWED_IMAGE_EXTENSIONS)}')
    if file_obj.size > MAX_IMAGE_SIZE_BYTES:
        raise ValidationError('Image file too large. Maximum size is 8MB.')


def validate_video_file(file_obj):
    ext = os.path.splitext(file_obj.name)[1].lower()
    if ext not in ALLOWED_VIDEO_EXTENSIONS:
        raise ValidationError(f'Unsupported video type "{ext}". Allowed: {", ".join(ALLOWED_VIDEO_EXTENSIONS)}')
    if file_obj.size > MAX_VIDEO_SIZE_BYTES:
        raise ValidationError('Video file too large. Maximum size is 50MB.')


def validate_indian_phone_number(value):
    digits = ''.join(filter(str.isdigit, value))
    if len(digits) == 12 and digits.startswith('91'):
        digits = digits[2:]
    if len(digits) != 10 or digits[0] not in '6789':
        raise ValidationError('Enter a valid 10-digit Indian mobile number.')
