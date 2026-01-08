# QR/Barcode Stock Tracking System

Flutter + Django powered inventory management with QR/Barcode scanning.

## Features
- 📱 Cross-platform mobile app (iOS/Android)
- 🔐 JWT authentication with role-based access
- 📷 Real-time QR/Barcode scanning
- 📊 Dashboard with statistics and charts
- 📦 Product CRUD with category management
- ➕➖ Stock IN/OUT operations
- 📋 Complete audit trail

## Quick Start

### Backend
```bash
cd backend
pip install -r requirements.txt
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver
```

### Mobile
```bash
cd mobile
flutter pub get
flutter run
```

## Tech Stack
- **Backend**: Django 4.2, Django REST Framework, SimpleJWT
- **Mobile**: Flutter 3.x, Riverpod, GoRouter, mobile_scanner
- **Architecture**: Clean Architecture (Domain/Data/Presentation)

## Project Structure
```
qr_stock_tracker/
├── backend/          # Django REST API
│   ├── users/        # Authentication
│   └── products/     # Inventory & Stock
└── mobile/           # Flutter app
    └── lib/features/ # Auth, Dashboard, Products, Scanner, Stock
```
