import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';

class RoutingService {
  /// Geocode a place name using Nominatim (free, same as web app)
  static Future<Map<String, dynamic>?> geocode(String place) async {
    final url = Uri.parse(
      'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent('$place, India')}&format=json&limit=1',
    );
    final res = await http.get(url, headers: {'User-Agent': 'VoltRoute/1.0'});
    if (res.statusCode != 200) return null;
    final data = jsonDecode(res.body) as List;
    if (data.isEmpty) return null;
    return {
      'lat': double.parse(data[0]['lat']),
      'lng': double.parse(data[0]['lon']),
      'name': data[0]['display_name'],
    };
  }

  /// Get route using OSRM (free, same as web app)
  static Future<Map<String, dynamic>?> getRoute(
    double srcLat, double srcLng,
    double dstLat, double dstLng,
  ) async {
    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/$srcLng,$srcLat;$dstLng,$dstLat?overview=full&geometries=geojson',
    );
    final res = await http.get(url);
    if (res.statusCode != 200) return null;
    final data = jsonDecode(res.body);
    if (data['routes'] == null || (data['routes'] as List).isEmpty) return null;
    final route = data['routes'][0];
    final coords = (route['geometry']['coordinates'] as List)
        .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
        .toList();
    return {
      'distanceKm': double.parse(((route['distance'] as num) / 1000).toStringAsFixed(1)),
      'durationMin': ((route['duration'] as num) / 60).round(),
      'polylinePoints': coords,
    };
  }

  /// Autocomplete suggestions from Nominatim
  static Future<List<Map<String, dynamic>>> autocomplete(String query) async {
    if (query.length < 2) return [];
    final url = Uri.parse(
      'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent('$query, India')}&format=json&limit=5&addressdetails=1&countrycodes=in',
    );
    final res = await http.get(url, headers: {'User-Agent': 'VoltRoute/1.0'});
    if (res.statusCode != 200) return [];
    final data = jsonDecode(res.body) as List;
    return data.map((d) => {
      'name': (d['display_name'] as String).split(',')[0],
      'fullName': d['display_name'],
      'lat': double.parse(d['lat']),
      'lng': double.parse(d['lon']),
    }).toList();
  }
}
