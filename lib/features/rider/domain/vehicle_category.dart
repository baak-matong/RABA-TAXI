enum VehicleCategory {
  boda('Raba Boda', 'Motorcycle', 'assets/images/raba_logo.png'),
  tukTuk('Rickshaw / Tuk-Tuk', 'Short neighborhood trips', ''),
  economy('Economy Car', 'Standard sedan', ''),
  comfort('Comfort / VIP', 'AC sedan or SUV', ''),
  parcel('Parcel Delivery', 'Send a package', '');

  const VehicleCategory(this.label, this.description, this.asset);
  final String label;
  final String description;
  final String asset;
}
