import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/trip.dart';
import '../models/vehicle.dart';
import '../services/trip_service.dart';

// Trip list
final tripsProvider = FutureProvider<List<Trip>>((ref) => TripService.getTrips());

// Active trip plan state
class TripPlanState {
  final String source;
  final String destination;
  final double? srcLat, srcLng, dstLat, dstLng;
  final Vehicle? selectedVehicle;
  final double batteryPercent;
  final String routeType;
  final bool isLoading;
  final Map<String, dynamic>? result;
  final List<LatLng> polylinePoints;

  const TripPlanState({
    this.source = '',
    this.destination = '',
    this.srcLat, this.srcLng, this.dstLat, this.dstLng,
    this.selectedVehicle,
    this.batteryPercent = 85,
    this.routeType = 'fastest',
    this.isLoading = false,
    this.result,
    this.polylinePoints = const [],
  });

  TripPlanState copyWith({
    String? source, String? destination,
    double? srcLat, double? srcLng, double? dstLat, double? dstLng,
    Vehicle? selectedVehicle, double? batteryPercent, String? routeType,
    bool? isLoading, Map<String, dynamic>? result, List<LatLng>? polylinePoints,
  }) => TripPlanState(
    source: source ?? this.source,
    destination: destination ?? this.destination,
    srcLat: srcLat ?? this.srcLat, srcLng: srcLng ?? this.srcLng,
    dstLat: dstLat ?? this.dstLat, dstLng: dstLng ?? this.dstLng,
    selectedVehicle: selectedVehicle ?? this.selectedVehicle,
    batteryPercent: batteryPercent ?? this.batteryPercent,
    routeType: routeType ?? this.routeType,
    isLoading: isLoading ?? this.isLoading,
    result: result ?? this.result,
    polylinePoints: polylinePoints ?? this.polylinePoints,
  );
}

class TripPlanNotifier extends StateNotifier<TripPlanState> {
  TripPlanNotifier() : super(const TripPlanState());

  void setSource(String s, {double? lat, double? lng}) =>
      state = state.copyWith(source: s, srcLat: lat, srcLng: lng);

  void setDestination(String d, {double? lat, double? lng}) =>
      state = state.copyWith(destination: d, dstLat: lat, dstLng: lng);

  void setVehicle(Vehicle v) => state = state.copyWith(selectedVehicle: v);
  void setBattery(double b) => state = state.copyWith(batteryPercent: b);
  void setRouteType(String r) => state = state.copyWith(routeType: r);
  void setLoading(bool l) => state = state.copyWith(isLoading: l);
  void setResult(Map<String, dynamic> r, List<LatLng> pts) =>
      state = state.copyWith(result: r, polylinePoints: pts, isLoading: false);
  void reset() => state = const TripPlanState();
}

final tripPlanProvider = StateNotifierProvider<TripPlanNotifier, TripPlanState>(
  (_) => TripPlanNotifier(),
);
