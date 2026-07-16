from django.urls import path
from rest_framework_simplejwt.views import TokenRefreshView

from . import views

app_name = 'users'

urlpatterns = [
    path('login/', views.FirebaseLoginView.as_view(), name='firebase-login'),
    path('logout/', views.LogoutView.as_view(), name='logout'),
    path('token/refresh/', TokenRefreshView.as_view(), name='token-refresh'),
    path('me/', views.MeView.as_view(), name='me'),
    path('fcm-token/', views.UpdateFCMTokenView.as_view(), name='fcm-token'),
    path('saved-listings/', views.SavedListingListCreateView.as_view(), name='saved-listings'),
    path('saved-listings/<int:pk>/', views.SavedListingDeleteView.as_view(), name='saved-listing-delete'),
    path('dev-login/', views.DevPhoneLoginView.as_view(), name='dev-login'),
]
