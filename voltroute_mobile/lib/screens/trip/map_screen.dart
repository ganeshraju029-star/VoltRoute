import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../constants/colors.dart';
import '../../constants/data.dart';
import '../../providers/trip_provider.dart';
import '../../services/trip_service.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});
  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  GoogleMapController? _mapCtrl;
  bool _saving = false;

  Set<Marker> _buildStationMarkers() {
    return chargingStations.map((s) => Marker(
      markerId: MarkerId(s['id'] as String),
      position: LatLng(s['lat'] as double, s['lng'] as double),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      infoWindow: InfoWindow(
        title: s['name'] as String,
        snippet: '${s['stationType']} · ${s['pricePerUnit'] == 0 ? 'Free' : '₹${s['pricePerUnit']}/kWh'}',
      ),
    )).toSet();
  }

  Future<void> _saveTrip(Map<String, dynamic> result) async {
    setState(() => _saving = true);
    try {
      await TripService.saveTrip({
        'source': result['source'], 'destination': result['destination'],
        'distanceKm': result['distanceKm'], 'durationMin': result['durationMin'],
        'batteryStartPercent': result['batteryStartPercent'],
        'batteryEndPercent': result['batteryEndPercent'],
        'energyNeededKwh': result['energyNeededKwh'],
        'estimatedCost': (result['bill'] as Map)['totalAmount'],
        'routeType': result['routeType'], 'status': 'planned',
        'vehicleName': result['vehicleName'],
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Trip saved!'), backgroundColor: AppColors.secondary,
        ));
        ref.invalidate(tripsProvider);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tripPlanProvider);
    final result = state.result;
    if (result == null) return const Scaffold(body: Center(child: Text('No trip data')));

    final bill = result['bill'] as Map<String, dynamic>;
    final fuel = result['fuelComparison'] as Map<String, double>;
    final isReachable = result['isReachable'] as bool;

    return Scaffold(
      body: Stack(children: [
        // Map
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: state.polylinePoints.isNotEmpty ? state.polylinePoints.first : const LatLng(10.0, 76.3),
            zoom: 7,
          ),
          onMapCreated: (c) {
            _mapCtrl = c;
            if (state.polylinePoints.isNotEmpty) {
              Future.delayed(const Duration(milliseconds: 300), () {
                _mapCtrl?.animateCamera(CameraUpdate.newLatLngBounds(
                  LatLngBounds(
                    southwest: LatLng(
                      state.polylinePoints.map((p) => p.latitude).reduce((a, b) => a < b ? a : b),
                      state.polylinePoints.map((p) => p.longitude).reduce((a, b) => a < b ? a : b),
                    ),
                    northeast: LatLng(
                      state.polylinePoints.map((p) => p.latitude).reduce((a, b) => a > b ? a : b),
                      state.polylinePoints.map((p) => p.longitude).reduce((a, b) => a > b ? a : b),
                    ),
                  ), 60,
                ));
              });
            }
          },
          polylines: state.polylinePoints.isNotEmpty ? {
            Polyline(
              polylineId: const PolylineId('route'),
              points: state.polylinePoints,
              color: AppColors.primary, width: 4,
            ),
          } : {},
          markers: {
            if (state.srcLat != null) Marker(
              markerId: const MarkerId('src'),
              position: LatLng(state.srcLat!, state.srcLng!),
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
              infoWindow: InfoWindow(title: state.source),
            ),
            if (state.dstLat != null) Marker(
              markerId: const MarkerId('dst'),
              position: LatLng(state.dstLat!, state.dstLng!),
              infoWindow: InfoWindow(title: state.destination),
            ),
            ..._buildStationMarkers(),
          },
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
        ),
        // Back button
        Positioned(top: 48, left: 16, child: CircleAvatar(
          backgroundColor: Colors.white,
          child: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.onSurface), onPressed: () => context.pop()),
        )),
        // Results panel
        Positioned(
          bottom: 0, left: 0, right: 0,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 16)],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 16),
              Text('${state.source} → ${state.destination}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16), overflow: TextOverflow.ellipsis),
              const SizedBox(height: 12),
              // Stats row
              Row(children: [
                _InfoChip('${result['distanceKm']} km', Icons.straighten),
                const SizedBox(width: 8),
                _InfoChip(_formatDuration(result['durationMin'] as int), Icons.access_time),
                const SizedBox(width: 8),
                _InfoChip('${(result['energyNeededKwh'] as double).toStringAsFixed(1)} kWh', Icons.bolt),
              ]),
              const SizedBox(height: 12),
              // Reachability
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isReachable ? AppColors.secondary.withOpacity(0.1) : AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(children: [
                  Icon(isReachable ? Icons.check_circle : Icons.warning, color: isReachable ? AppColors.secondary : AppColors.warning, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(
                    isReachable ? 'Destination reachable! Battery at ${(result['batteryEndPercent'] as double).toStringAsFixed(0)}% on arrival'
                        : 'Charging required en route',
                    style: TextStyle(color: isReachable ? AppColors.secondary : AppColors.warning, fontWeight: FontWeight.w600, fontSize: 13),
                  )),
                ]),
              ),
              const SizedBox(height: 12),
              // Cost row
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Total Cost', style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12)),
                  Text('₹${bill['totalAmount']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.primary)),
                ]),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  const Text('vs Petrol', style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12)),
                  Text('Save ₹${fuel['savingsVsPetrol']?.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.secondary)),
                ]),
              ]),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: OutlinedButton.icon(
                  onPressed: () => context.push('/billing'),
                  icon: const Icon(Icons.receipt_long, size: 16),
                  label: const Text('View Bill'),
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.primary, side: const BorderSide(color: AppColors.primary)),
                )),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton.icon(
                  onPressed: _saving ? null : () => _saveTrip(result),
                  icon: _saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.save, size: 16),
                  label: const Text('Save Trip'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary, foregroundColor: Colors.white),
                )),
              ]),
              const SizedBox(height: 8),
            ]),
          ),
        ),
      ]),
    );
  }

  String _formatDuration(int min) {
    final h = min ~/ 60; final m = min % 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }
}

class _InfoChip extends StatelessWidget {
  final String label; final IconData icon;
  const _InfoChip(this.label, this.icon);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: AppColors.surfaceContainer, borderRadius: BorderRadius.circular(8)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: AppColors.primary),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    ]),
  );
}
