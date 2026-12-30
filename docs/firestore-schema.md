# Firestore schema

## users/{uid}
- `uid`: string
- `name`: string
- `phone`: string, E.164 (+211...)
- `role`: `rider | driver | admin | dispatcher`
- `createdAt`, `updatedAt`: timestamp
- `preferredLanguage`: string
- `corporateAccountId`: string|null

## drivers/{uid}
- `uid`, `name`, `phone`
- `vehicleType`: `boda | tuk_tuk | economy | comfort`
- `plateNumber`, `vehicleRegistrationPath`, `licensePath`, `profilePhotoUrl`
- `verificationStatus`: `pending | approved | rejected`
- `online`: boolean
- `rating`: number
- `commissionPercent`: number
- `createdAt`, `updatedAt`: timestamp

Live driver coordinates belong in Realtime Database:
`/driverLocations/{driverUid}` = `{lat, lng, heading, accuracy, updatedAt}`.
Only the authenticated driver should write their own location. Riders should only
receive location data for their currently assigned active ride.

## rides/{rideId}
- `riderId`, `driverId`
- `vehicleType`
- `pickup`, `destination`: `{name, neighborhood, lat, lng}`
- `distanceKm`, `fareSSP`, `currency`
- `paymentMethod`: `cash | m_gurush | mtn_momo | corporate_voucher`
- `voucherCode`: string|null
- `status`: `searching | accepted | arrived | in_progress | completed | cancelled | no_driver_available`
- `source`: `app | whatsapp | phone | dispatcher`
- `createdAt`, `updatedAt`, `acceptedAt`, `completedAt`

## landmarks/{landmarkId}
- `name`, `neighborhood`, `lat`, `lng`
- `category`: `market | neighborhood | airport | hospital | other`
- `active`: boolean

## pricingConfig/{vehicleType}
- `vehicleType`
- `baseFareSSP`, `perKmSSP`, `minimumFareSSP`
- `surgeMultiplier`, `commissionPercent`
- `active`, `updatedAt`, `updatedBy`

## Additional recommended collections
- `corporateAccounts/{accountId}` and `vouchers/{voucherId}`
- `payments/{paymentId}`
- `rideEvents/{eventId}` for immutable audit history
- `supportBookings/{bookingId}` for call/WhatsApp bookings entered by dispatch
