from django.urls import path

from . import views

app_name = 'mandi_prices'

urlpatterns = [
    path('', views.MandiPriceListView.as_view(), name='list'),
]
