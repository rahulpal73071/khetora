import logging

from rest_framework.views import exception_handler

logger = logging.getLogger('khetora')


def custom_exception_handler(exc, context):
    """Wraps DRF's default handler to produce a consistent error envelope
    for the Flutter app's global error handler / snackbar system."""
    response = exception_handler(exc, context)

    if response is not None:
        error_payload = {
            'success': False,
            'status_code': response.status_code,
            'errors': response.data,
        }
        response.data = error_payload
    else:
        logger.exception('Unhandled exception: %s', exc, extra={'context': str(context)})

    return response
