from django.urls import path

from . import views

app_name = 'equipment_rental'

urlpatterns = [
    path('listings/', views.EquipmentListingListCreateView.as_view(), name='listing-list-create'),
    path('listings/<int:pk>/', views.EquipmentListingDetailView.as_view(), name='listing-detail'),
    path('my-listings/', views.MyEquipmentListingsView.as_view(), name='my-listings'),
]
