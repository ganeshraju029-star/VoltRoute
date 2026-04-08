import 'package:google_maps_flutter/google_maps_flutter.dart';

class Station {
  final String id;
  final String name;
  final String city;
  final String state;
  final double lat;
  final double lng;
  final String stationType;
  final double pricePerUnit;
  final bool isBatterySwapAvailable;

  const Station({
    required this.id,
    required this.name,
    required this.city,
    required this.state,
    required this.lat,
    required this.lng,
    required this.stationType,
    required this.pricePerUnit,
    required this.isBatterySwapAvailable,
  });

  factory Station.fromMap(Map<String, dynamic> map) => Station(
    id: map['id']?.toString() ?? '',
    name: map['name']?.toString() ?? '',
    city: map['city']?.toString() ?? '',
    state: map['state']?.toString() ?? '',
    lat: (map['lat'] as num?)?.toDouble() ?? 0,
    lng: (map['lng'] as num?)?.toDouble() ?? 0,
    stationType: map['stationType']?.toString() ?? '',
    pricePerUnit: (map['pricePerUnit'] as num?)?.toDouble() ?? 0,
    isBatterySwapAvailable: map['isBatterySwapAvailable'] as bool? ?? false,
  );

  LatLng get latLng => LatLng(lat, lng);

  String get priceLabel => pricePerUnit == 0 ? 'Free' : '₹${pricePerUnit.toStringAsFixed(0)}/kWh';

  double distanceTo(double userLat, double userLng) {
    final dLat = lat - userLat;
    final dLng = lng - userLng;
    return (dLat * dLat + dLng * dLng) * 111 * 111;
  }
}
