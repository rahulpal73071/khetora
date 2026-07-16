from django.conf import settings
from django.conf.urls.static import static
from django.contrib import admin
from django.urls import include, path
from drf_yasg import openapi
from drf_yasg.views import get_schema_view
from rest_framework import permissions

schema_view = get_schema_view(
    openapi.Info(
        title="Khetora API",
        default_version='v1',
        description="Indian Agriculture Super App - REST API documentation",
        contact=openapi.Contact(email="dev@khetora.com"),
        license=openapi.License(name="Proprietary"),
    ),
    public=False,
    permission_classes=(permissions.IsAuthenticatedOrReadOnly,),
)

urlpatterns = [
    path('admin/', admin.site.urls),

    # Swagger / API docs
    path('api/docs/', schema_view.with_ui('swagger', cache_timeout=0), name='schema-swagger-ui'),
    path('api/redoc/', schema_view.with_ui('redoc', cache_timeout=0), name='schema-redoc'),

    # App APIs
    path('api/v1/auth/', include('apps.users.urls')),
    path('api/v1/land-leasing/', include('apps.land_leasing.urls')),
    path('api/v1/equipment/', include('apps.equipment_rental.urls')),
    path('api/v1/marketplace/', include('apps.marketplace.urls')),
    path('api/v1/chat/', include('apps.chat.urls')),
    path('api/v1/notifications/', include('apps.notifications.urls')),
    path('api/v1/weather/', include('apps.weather.urls')),
    path('api/v1/mandi-prices/', include('apps.mandi_prices.urls')),
]

if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
