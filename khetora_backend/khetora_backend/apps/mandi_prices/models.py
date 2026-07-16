from django.db import models

from apps.core.models import TimeStampedModel


class MandiPrice(TimeStampedModel):
    """Local cache of government mandi (market) prices, synced periodically
    from data.gov.in. Serving reads from this table (rather than hitting the
    government API on every request) keeps the app fast and resilient to
    upstream outages/rate limits."""

    state = models.CharField(max_length=100, db_index=True)
    district = models.CharField(max_length=100, db_index=True)
    market = models.CharField(max_length=150, db_index=True)
    commodity = models.CharField(max_length=100, db_index=True)
    variety = models.CharField(max_length=100, blank=True)
    grade = models.CharField(max_length=50, blank=True)

    min_price = models.DecimalField(max_digits=10, decimal_places=2)
    max_price = models.DecimalField(max_digits=10, decimal_places=2)
    modal_price = models.DecimalField(max_digits=10, decimal_places=2)

    price_date = models.DateField(db_index=True)

    class Meta:
        db_table = 'mandi_prices'
        ordering = ['-price_date', 'commodity']
        indexes = [models.Index(fields=['state', 'district', 'commodity', 'price_date'])]
        unique_together = ('state', 'district', 'market', 'commodity', 'variety', 'price_date')

    def __str__(self):
        return f'{self.commodity} @ {self.market}, {self.district} ({self.price_date})'
