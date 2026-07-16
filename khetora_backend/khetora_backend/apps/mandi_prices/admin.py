from django.contrib import admin

from .models import MandiPrice


@admin.register(MandiPrice)
class MandiPriceAdmin(admin.ModelAdmin):
    list_display = ('commodity', 'variety', 'market', 'district', 'state', 'modal_price', 'price_date')
    list_filter = ('state', 'district', 'price_date')
    search_fields = ('commodity', 'market', 'variety')
