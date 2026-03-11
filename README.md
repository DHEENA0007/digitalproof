# Digital Proof-of-Presence System

A secure attendance verification and certificate generation platform designed for colleges, training institutions, and companies.

## Tech Stack
- **Backend:** Python Django REST Framework
- **Frontend:** Flutter (Mobile-first)
- **Database:** SQLite (default for dev) / PostgreSQL (recommended for production)

## Key Features
- **Geo-fencing:** Verifies user location within set radius.
- **Time Validation:** Validates check-ins within specific time windows.
- **Dynamic Codes:** Uses rolling event codes to prevent proxy attendance.
- **Timeline UI:** Modern, non-card based typography-focused design.
- **Fraud Detection:** Tracks IP and device IDs.
- **Automated Certificates:** Generates secure PDF certificates with QR verification.

## Setup Instructions

### Backend (Django)
1. Navigate to `backend/`
2. Install dependencies: `pip install django djangorestframework django-cors-headers djangorestframework-simplejwt`
3. Run migrations: `python manage.py migrate`
4. Start server: `python manage.py runserver`

### Frontend (Flutter)
1. Navigate to `frontend/`
2. Get dependencies: `flutter pub get`
3. Update `lib/core/api_client.dart` with your local IP if running on a physical device.
4. Run app: `flutter run`

## API Endpoints
- `POST /api/accounts/register/` - User registration
- `POST /api/accounts/login/` - JWT Login
- `GET /api/events/events/` - List events
- `POST /api/events/checkin/` - Perform presence verification
- `GET /api/certificates/verify/<cert_id>/` - Public certificate verification
