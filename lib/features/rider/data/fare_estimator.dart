import '../domain/vehicle_category.dart';

class FareEstimator {
  // These are DEVELOPMENT PLACEHOLDERS only. Replace with values fetched
  // from Firestore PricingConfig before accepting real bookings.
  static const Map<VehicleCategory, double> baseFare = {
    VehicleCategory.boda: 1500,
    VehicleCategory.tukTuk: 2500,
    VehicleCategory.economy: 4000,
    VehicleCategory.comfort: 7000,
    VehicleCategory.parcel: 3000,
  };
  static const Map<VehicleCategory, double> perKm = {
    VehicleCategory.boda: 500,
    VehicleCategory.tukTuk: 700,
    VehicleCategory.economy: 1000,
    VehicleCategory.comfort: 1800,
    VehicleCategory.parcel: 800,
  };

  static int estimate(VehicleCategory category, double distanceKm) {
    final raw = (baseFare[category]! + perKm[category]! * distanceKm).ceil();
    return raw;
  }
}
