import { onCall, HttpsError } from "firebase-functions/v2/https";
import { initializeApp } from "firebase-admin/app";
import { getFirestore, FieldValue } from "firebase-admin/firestore";

initializeApp();
const db = getFirestore();

type FareInput = {
  vehicleType: string;
  distanceKm: number;
};

export const calculateFare = onCall(async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Login required.");
  const data = request.data as FareInput;
  if (!data.vehicleType || !Number.isFinite(data.distanceKm) ||
      data.distanceKm < 0 || data.distanceKm > 200) {
    throw new HttpsError("invalid-argument", "Invalid fare request.");
  }
  const config = await db.collection("pricingConfig").doc(data.vehicleType).get();
  if (!config.exists) throw new HttpsError("not-found", "Vehicle pricing unavailable.");
  const p = config.data()!;
  const base = Number(p.baseFareSSP);
  const perKm = Number(p.perKmSSP);
  const minimum = Number(p.minimumFareSSP ?? 0);
  const surge = Number(p.surgeMultiplier ?? 1);
  if (![base, perKm, minimum, surge].every(Number.isFinite) || surge <= 0) {
    throw new HttpsError("failed-precondition", "Pricing configuration is invalid.");
  }
  const fare = Math.max(minimum, Math.ceil((base + perKm * data.distanceKm) * surge));
  return { fareSSP: fare, currency: "SSP", distanceKm: data.distanceKm };
});

export const createRide = onCall(async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Login required.");
  const { pickup, destination, vehicleType, paymentMethod } = request.data;
  if (!pickup?.name || !destination?.name || !vehicleType) {
    throw new HttpsError("invalid-argument", "Pickup, destination and vehicle are required.");
  }
  const ride = await db.collection("rides").add({
    riderId: request.auth.uid,
    driverId: null,
    pickup, destination, vehicleType, paymentMethod: paymentMethod ?? "cash",
    status: "searching",
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp()
  });
  return { rideId: ride.id };
});
