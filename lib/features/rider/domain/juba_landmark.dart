class JubaLandmark {
  const JubaLandmark(this.name, this.neighborhood, this.lat, this.lng);
  final String name;
  final String neighborhood;
  final double lat;
  final double lng;
}

// Seed list for UI/testing only. Verify coordinates and manage the production
// list from the Firestore `landmarks` collection.
const jubaLandmarks = <JubaLandmark>[
  JubaLandmark('Thongpiny', 'Thongpiny', 4.8580, 31.5940),
  JubaLandmark('Munuki', 'Munuki', 4.8420, 31.5780),
  JubaLandmark('Hai Cinema', 'Hai Cinema', 4.8510, 31.6050),
  JubaLandmark('Konyo Konyo Market', 'Konyo Konyo', 4.8510, 31.5900),
  JubaLandmark('Airport Road', 'Airport Road', 4.8660, 31.6010),
  JubaLandmark('Jebel', 'Jebel', 4.8890, 31.5650),
  JubaLandmark('Juba International Airport', 'Airport', 4.8720, 31.6010),
];
