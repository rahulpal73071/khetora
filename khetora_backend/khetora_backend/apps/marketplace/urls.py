from django.urls import path

from . import views

app_name = 'marketplace'

urlpatterns = [
    path('listings/', views.CropListingListCreateView.as_view(), name='listing-list-create'),
    path('listings/<int:pk>/', views.CropListingDetailView.as_view(), name='listing-detail'),
    path('my-listings/', views.MyCropListingsView.as_view(), name='my-listings'),
]
