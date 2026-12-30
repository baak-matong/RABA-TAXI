import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/fare_estimator.dart';
import '../domain/juba_landmark.dart';
import '../domain/vehicle_category.dart';

class RiderHomeScreen extends ConsumerStatefulWidget {
  const RiderHomeScreen({super.key});
  @override
  ConsumerState<RiderHomeScreen> createState() => _RiderHomeScreenState();
}

class _RiderHomeScreenState extends ConsumerState<RiderHomeScreen> {
  static const _juba = LatLng(4.8594, 31.5713);
  GoogleMapController? _map;
  VehicleCategory _vehicle = VehicleCategory.boda;
  JubaLandmark _pickup = jubaLandmarks[1];
  JubaLandmark _dropoff = jubaLandmarks[3];
  bool _showUsd = false;
  bool _mapReady = false;

  // Configure a current, verified exchange rate in Remote Config/backend.
  // This display rate is a placeholder and must not be used for settlement.
  static const double _illustrativeSspPerUsd = 4500;

  double get _distanceKm {
    const earth = 6371.0;
    final dLat = (_dropoff.lat - _pickup.lat) * math.pi / 180;
    final dLon = (_dropoff.lng - _pickup.lng) * math.pi / 180;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_pickup.lat * math.pi / 180) *
        math.cos(_dropoff.lat * math.pi / 180) *
        math.sin(dLon / 2) * math.sin(dLon / 2);
    return earth * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  int get _fare => FareEstimator.estimate(_vehicle, _distanceKm);

  Future<void> _openWhatsApp() async {
    // Replace with RABA's verified booking number in international format.
    const supportNumber = '211925555660';
    final message = Uri.encodeComponent(
      'Hello RABA, I need a ${_vehicle.label} booking in Juba. '
      'Pickup: ${_pickup.name}. Destination: ${_dropoff.name}. '
      'Please confirm availability and fare in SSP.');
    final uri = Uri.parse('https://wa.me/$supportNumber?text=$message');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('WhatsApp could not be opened. Please call RABA.')),
      );
    }
  }

  Future<void> _callRaba() async {
    // Replace with RABA's verified phone number.
    final uri = Uri(scheme: 'tel', path: '+211925555660');
    await launchUrl(uri);
  }

  Future<void> _chooseLandmark(bool isPickup) async {
    final selected = await showModalBottomSheet<JubaLandmark>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Choose a Juba landmark',
                style: TextStyle(fontWeight: FontWeight.bold))),
            ...jubaLandmarks.map((place) => ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(place.name),
              subtitle: Text(place.neighborhood),
              onTap: () => Navigator.pop(context, place),
            )),
          ],
        ),
      ),
    );
    if (selected == null) return;
    setState(() {
      if (isPickup) {
        _pickup = selected;
      } else {
        _dropoff = selected;
      }
    });
    _map?.animateCamera(CameraUpdate.newLatLng(
      LatLng(selected.lat, selected.lng)));
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>{
      Marker(markerId: const MarkerId('pickup'),
        position: LatLng(_pickup.lat, _pickup.lng),
        infoWindow: InfoWindow(title: 'Pickup: ${_pickup.name}')),
      Marker(markerId: const MarkerId('dropoff'),
        position: LatLng(_dropoff.lat, _dropoff.lng),
        infoWindow: InfoWindow(title: 'Drop-off: ${_dropoff.name}')),
    };

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(children: [
          Image.asset('assets/images/raba_logo.png', width: 42, height: 42,
              fit: BoxFit.contain),
          const SizedBox(width: 10),
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('RABA', style: TextStyle(fontWeight: FontWeight.w900)),
            Text('Taxi & Delivery · Juba',
                style: TextStyle(fontSize: 11, color: Colors.black54)),
          ]),
        ]),
        actions: [
          IconButton(tooltip: 'Call RABA', onPressed: _callRaba,
              icon: const Icon(Icons.call_outlined)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 235,
              child: GoogleMap(
                initialCameraPosition: const CameraPosition(
                  target: _juba, zoom: 13.2),
                onMapCreated: (controller) {
                  _map = controller;
                  setState(() => _mapReady = true);
                },
                markers: markers,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
              ),
            ),
          ),
          const SizedBox(height: 14),
          _locationTile(
            icon: Icons.radio_button_checked,
            color: Colors.green,
            label: 'PICKUP LOCATION',
            value: _pickup.name,
            onTap: () => _chooseLandmark(true),
          ),
          const SizedBox(height: 8),
          _locationTile(
            icon: Icons.location_on,
            color: Colors.red,
            label: 'DROP-OFF LOCATION',
            value: _dropoff.name,
            onTap: () => _chooseLandmark(false),
          ),
          const SizedBox(height: 20),
          const Text('Choose your ride',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          SizedBox(
            height: 118,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: VehicleCategory.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 9),
              itemBuilder: (context, index) {
                final item = VehicleCategory.values[index];
                final selected = item == _vehicle;
                final icons = {
                  VehicleCategory.boda: Icons.two_wheeler,
                  VehicleCategory.tukTuk: Icons.electric_rickshaw,
                  VehicleCategory.economy: Icons.directions_car,
                  VehicleCategory.comfort: Icons.airport_shuttle,
                  VehicleCategory.parcel: Icons.local_shipping,
                };
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => _vehicle = item),
                  child: Container(
                    width: 132,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFFE5F5FD) : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? const Color(0xFF079FE0) : Colors.black12,
                        width: selected ? 2 : 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(icons[item], color: const Color(0xFF079FE0), size: 28),
                        Text(item.label, maxLines: 2,
                          style: const TextStyle(fontWeight: FontWeight.bold,
                              fontSize: 12)),
                        Text(item.description, maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 10, color: Colors.black54)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Colors.black12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Estimated fare',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('SSP')),
                      ButtonSegment(value: true, label: Text('USD')),
                    ],
                    selected: {_showUsd},
                    onSelectionChanged: (value) =>
                      setState(() => _showUsd = value.first),
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  ),
                ]),
                const SizedBox(height: 8),
                Text(_showUsd
                  ? '\$${(_fare / _illustrativeSspPerUsd).toStringAsFixed(2)}'
                  : '${_fare.toString()} SSP',
                  style: const TextStyle(fontSize: 28,
                    fontWeight: FontWeight.w900, color: Color(0xFF079FE0))),
                Text('${_distanceKm.toStringAsFixed(1)} km · ${_vehicle.label}',
                  style: const TextStyle(color: Colors.black54, fontSize: 12)),
                const SizedBox(height: 8),
                const Text('Indicative estimate. Final fare is confirmed by RABA.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black45, fontSize: 10)),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _openWhatsApp,
            icon: const Icon(Icons.chat),
            label: const Text('Book via WhatsApp'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: const Color(0xFF159B62)),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _callRaba,
            icon: const Icon(Icons.call),
            label: const Text('Call RABA to book'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48)),
          ),
          const SizedBox(height: 8),
          const Text(
            'Low-data mode: landmark selection and fare preview remain available. '
            'Online ride requests require a connection; WhatsApp or phone booking '
            'can be used when mobile data is unavailable.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _locationTile({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 9,
                color: Colors.black45, fontWeight: FontWeight.bold)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
            ])),
          const Icon(Icons.chevron_right, color: Colors.black45),
        ]),
      ),
    ),
  );
}
