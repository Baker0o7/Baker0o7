# ROYAL BIKES (Flutter)

A bike rental app prototype built with Flutter for **Kenya, Malindi (Mambrui Sand Dunes)** featuring:

- Ride timer
- GPS tracking
- Payments in Kenyan Shilling (KES)
- M-Pesa payment flow (simulated integration service)
- Sales record per rent
- Receipt generation after each successful payment
- Admin dashboard for total rentals, sales, and distance

## Rental pricing packages (KES)

- 5 min: KES 1,000
- 10 min: KES 1,800
- 15 min: KES 2,200
- 20 min: KES 2,500
- 30 min: KES 3,500
- 1 hour: KES 6,000

> Billing logic rounds to the nearest package boundary. For rides above 1 hour, billing continues in hourly package steps.

## Quick start

1. Install Flutter SDK.
2. Run:

```bash
flutter pub get
flutter run
```

## Project structure

- `lib/main.dart` – app shell and tab navigation
- `lib/screens/rental_screen.dart` – rental flow and receipt display
- `lib/screens/admin_dashboard_screen.dart` – admin metrics and sales records
- `lib/services/rental_controller.dart` – timer, ride lifecycle, and package pricing logic
- `lib/services/location_service.dart` – GPS tracking and permission handling
- `lib/services/payment_service.dart` – M-Pesa payment service abstraction
- `lib/models/rental_record.dart` – rent/sales record model

## Notes

- M-Pesa is implemented as a mock service (`PaymentService`) to keep the app runnable without backend credentials.
- You can replace `PaymentService.chargeMpesa` with your real Safaricom Daraja API flow.
