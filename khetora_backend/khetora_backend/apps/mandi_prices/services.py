import logging
from datetime import datetime

import requests
from celery import shared_task
from django.conf import settings

from .models import MandiPrice

logger = logging.getLogger('khetora')

DATA_GOV_IN_BASE_URL = 'https://api.data.gov.in/resource'


class MandiPriceSyncError(Exception):
    pass


def fetch_and_store_daily_mandi_prices(state: str | None = None, limit: int = 500) -> int:
    """
    Pulls the "Current Daily Price of Various Commodities" dataset from
    data.gov.in (free, requires a personal API key from
    https://data.gov.in/user/register) and upserts it into MandiPrice.

    Returns the number of rows synced. Designed to be safe to call
    repeatedly (e.g. via Celery beat, hourly) - existing rows for the same
    (state, district, market, commodity, variety, date) are updated in place.
    """
    if not settings.DATA_GOV_IN_API_KEY:
        raise MandiPriceSyncError(
            'DATA_GOV_IN_API_KEY is not configured. Register for a free key at '
            'https://data.gov.in/user/register and set it in your .env file.'
        )

    url = f'{DATA_GOV_IN_BASE_URL}/{settings.DATA_GOV_IN_MANDI_RESOURCE_ID}'
    params = {
        'api-key': settings.DATA_GOV_IN_API_KEY,
        'format': 'json',
        'limit': limit,
    }
    if state:
        params['filters[state]'] = state

    try:
        response = requests.get(url, params=params, timeout=15)
        response.raise_for_status()
        payload = response.json()
    except requests.RequestException as exc:
        logger.error('data.gov.in mandi price fetch failed: %s', exc)
        raise MandiPriceSyncError('Unable to reach the mandi price data source.') from exc

    records = payload.get('records', [])
    synced = 0

    for record in records:
        try:
            price_date = datetime.strptime(record['arrival_date'], '%d/%m/%Y').date()
            MandiPrice.objects.update_or_create(
                state=record.get('state', '').strip(),
                district=record.get('district', '').strip(),
                market=record.get('market', '').strip(),
                commodity=record.get('commodity', '').strip(),
                variety=record.get('variety', '').strip(),
                price_date=price_date,
                defaults={
                    'grade': record.get('grade', '').strip(),
                    'min_price': record.get('min_price') or 0,
                    'max_price': record.get('max_price') or 0,
                    'modal_price': record.get('modal_price') or 0,
                },
            )
            synced += 1
        except (KeyError, ValueError) as exc:
            logger.warning('Skipping malformed mandi price record %s: %s', record, exc)
            continue

    return synced


@shared_task
def sync_mandi_prices_task():
    """Celery beat task - schedule this hourly/daily in django-celery-beat's
    periodic task admin once DATA_GOV_IN_API_KEY is configured."""
    try:
        count = fetch_and_store_daily_mandi_prices()
        logger.info('Synced %s mandi price records.', count)
        return count
    except MandiPriceSyncError as exc:
        logger.error(str(exc))
        return 0
