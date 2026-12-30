# RABA Taxi & Delivery — Juba

Flutter starter implementation for a Juba-focused ride-hailing and parcel delivery service.

## Included in this starter
- Flutter app scaffold with Riverpod
- Rider home screen with Google Map, landmark selectors, vehicle categories
- SSP fare estimate with illustrative USD display
- WhatsApp and phone booking fallbacks
- Transparent RABA logo asset
- Firestore security-rule starting point
- Cloud Functions for server-side fare calculation and ride creation

## Important before production
1. Run `flutterfire configure` and initialize Firebase in `lib/main.dart`.
2. Add Google Maps API keys to Android and iOS platform configuration.
3. RABA booking contact is configured as `+211 925 555 660` for WhatsApp and phone fallback.
4. Replace demo fare constants and the illustrative USD conversion with admin-managed pricing and a verified exchange-rate source.
5. Verify every landmark coordinate with local operations.
6. Implement phone OTP, driver app, dispatch dashboard, FCM, live GPS, payments, corporate vouchers and driver verification.
7. Tighten Firestore rules: ride status transitions and driver assignment should be callable server operations, not broad client updates.
8. Configure App Check, role-based custom claims, audit logs, rate limits and monitoring.

## Run
```bash
flutter pub get
flutter run
```

## Suggested project expansion
- `lib/features/auth/` — phone OTP and guest booking
- `lib/features/driver/` — online toggle, 30-second request alert, trip lifecycle and wallet
- `lib/features/booking/` — booking orchestration, payment and vouchers
- `lib/features/tracking/` — Realtime Database GPS stream
- `lib/features/admin/` — admin web dispatch panel
- `lib/core/offline/` — Hive cache and connectivity queue

## Pricing formula
`max(minimumFareSSP, (baseFareSSP + distanceKm * perKmSSP) * surgeMultiplier)`

The fare must be calculated and validated on Cloud Functions. The client-side calculator is only a preview.
