# Khetora Backend

Django REST + Channels backend for **Khetora**, the Indian agriculture super app
(farmland leasing, equipment rental, crop marketplace, weather, mandi prices,
realtime chat, notifications, profiles).

## Stack
- Django 5 + Django REST Framework
- PostgreSQL + PostGIS (geo "nearby" search on land/equipment/crop listings)
- Django Channels + Redis (WebSocket realtime chat)
- Celery + Celery Beat (background notification fan-out, mandi price sync)
- Firebase Admin SDK (verifies phone-OTP ID tokens; sends FCM push)
- JWT auth (SimpleJWT)
- Swagger/Redoc API docs (drf-yasg)
- Docker Compose + Nginx + Gunicorn/Daphne

## Local setup (without Docker)

```bash
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
###
cp .env.example .env
# edit .env: set a real DJANGO_SECRET_KEY, DB credentials, etc.

# You need PostgreSQL with the PostGIS extension enabled, and Redis running locally.
# Then:
python manage.py makemigrations
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver
```

For WebSocket chat locally: `daphne -b 0.0.0.0 -p 8001 config.asgi:application`
For background jobs locally: `celery -A config worker -l info` and `celery -A config beat -l info`

## Docker setup (recommended, mirrors production)

```bash
cp .env.example .env
# edit .env with real values

# Place your Firebase service account JSON at:
#   config/firebase-service-account.json
# (Firebase Console -> Project Settings -> Service Accounts -> Generate new private key)

docker compose up --build -d
docker compose exec backend python manage.py migrate
docker compose exec backend python manage.py createsuperuser
```

- REST API: `http://localhost/api/v1/...`
- Swagger docs: `http://localhost/api/docs/`
- Django admin: `http://localhost/admin/`
- WebSocket chat: `ws://localhost/ws/chat/<conversation_id>/?token=<jwt_access_token>`

## Required third-party credentials (you must obtain these yourself)

| Service | Why | Where to get it |
|---|---|---|
| Firebase project (Phone Auth + Cloud Messaging) | OTP login verification, push notifications | https://console.firebase.google.com |
| data.gov.in API key | Government mandi (market) price feed | https://data.gov.in/user/register (free) |

Weather uses **Open-Meteo**, which needs **no API key**.

## Authentication flow

1. Flutter app collects the mobile number, triggers Firebase Phone Auth, user enters the OTP SMS code.
2. Firebase SDK on-device returns a Firebase **ID token**.
3. Flutter app sends that ID token to `POST /api/v1/auth/login/`.
4. Backend verifies the token server-side via Firebase Admin SDK, creates/fetches the matching `User`, and returns Khetora's own JWT `access`/`refresh` pair.
5. All subsequent API calls use `Authorization: Bearer <access>`; Dio's interceptor (frontend) auto-refreshes on 401 using `refresh`.

This is the standard, secure production pattern — Firebase handles SMS delivery/OTP verification (which requires telecom-grade infrastructure you should not build yourself), while your backend remains the source of truth for user identity and permissions.

## Project layout

```
config/            settings, urls, asgi (channels routing), wsgi, celery app
apps/core/         shared base models, pagination, permissions, validators, rate-limit middleware
apps/users/        custom User model, Firebase login, profile, saved listings
apps/land_leasing/ farmland listings + media + geo search
apps/equipment_rental/  equipment listings + media + geo search
apps/marketplace/  crop listings + media + geo search
apps/chat/         Conversation/Message models + WebSocket consumer (JWT-authed)
apps/notifications/ FCM push service + Celery fan-out tasks + in-app feed
apps/weather/      Open-Meteo proxy with caching + agriculture tips
apps/mandi_prices/ data.gov.in sync (Celery task) + local cached price table
```

## Notes on what's deliberately left for you to configure

- **Migrations are not pre-generated** in this package (there's no live database in the environment that built this). Run `python manage.py makemigrations && python manage.py migrate` on first setup — Django will generate them from the models exactly as written.
- **Enable PostGIS** on your Postgres database once: `CREATE EXTENSION postgis;` (the `postgis/postgis` Docker image does this automatically).
- **Celery Beat schedule** for `sync_mandi_prices_task` and any weather-alert jobs should be added via Django Admin → Periodic Tasks (django-celery-beat) once deployed, so the sync interval is configurable without a redeploy.
- Standard Django security settings (`SECURE_SSL_REDIRECT`, HSTS, `ALLOWED_HOSTS`) are wired to environment variables — set them for your real domain before going live, the same way you already handle SSL termination for tcagro.com via Certbot/Nginx.
