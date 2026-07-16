import time
from collections import defaultdict, deque

from django.conf import settings
from django.http import JsonResponse


class RateLimitMiddleware:
    """Lightweight in-memory sliding-window rate limiter as defense-in-depth
    on top of DRF's throttle classes (protects unauthenticated/non-DRF routes too).
    In multi-worker production deployments this is backed by Redis via
    ScopedRateThrottle for authenticated API routes; this middleware guards
    the rest (e.g. admin login, health checks) from brute force."""

    WINDOW_SECONDS = 60
    MAX_REQUESTS = 120

    def __init__(self, get_response):
        self.get_response = get_response
        self.hits = defaultdict(deque)

    def __call__(self, request):
        if settings.DEBUG:
            return self.get_response(request)

        ip = self._get_client_ip(request)
        now = time.time()
        window = self.hits[ip]

        while window and window[0] < now - self.WINDOW_SECONDS:
            window.popleft()

        if len(window) >= self.MAX_REQUESTS:
            return JsonResponse(
                {'success': False, 'errors': 'Too many requests. Please slow down.'},
                status=429,
            )

        window.append(now)
        return self.get_response(request)

    @staticmethod
    def _get_client_ip(request):
        forwarded = request.META.get('HTTP_X_FORWARDED_FOR')
        if forwarded:
            return forwarded.split(',')[0].strip()
        return request.META.get('REMOTE_ADDR', 'unknown')
