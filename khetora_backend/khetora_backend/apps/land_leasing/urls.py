from django.urls import path

from . import views

app_name = 'land_leasing'

urlpatterns = [
    path('listings/', views.LandListingListCreateView.as_view(), name='listing-list-create'),
    path('listings/<int:pk>/', views.LandListingDetailView.as_view(), name='listing-detail'),
    path('listings/<int:pk>/mark-leased/', views.MarkLandListingLeasedView.as_view(), name='listing-mark-leased'),
    path('my-listings/', views.MyLandListingsView.as_view(), name='my-listings'),
]
