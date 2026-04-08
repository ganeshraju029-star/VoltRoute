import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../constants/colors.dart';
import '../../constants/data.dart';
import '../../models/station.dart';

class StationsScreen extends StatefulWidget {
  const StationsScreen({super.key});
  @override
  State<StationsScreen> createState() => _StationsScreenState();
}

class _StationsScreenState extends State<StationsScreen> {
  String _filter = 'All';
  String _search = '';
  final _searchCtrl = TextEditingController();

  List<Station> get _stations {
    var list = chargingStations.map((s) => Station.fromMap(s)).toList();
    if (_filter != 'All') list = list.where((s) => s.stationType.contains(_filter)).toList();
    if (_search.isNotEmpty) list = list.where((s) =>
        s.name.toLowerCase().contains(_search.toLowerCase()) ||
        s.city.toLowerCase().contains(_search.toLowerCase())).toList();
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Charging Stations', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white, elevation: 0,
      ),
      body: Column(children: [
        // Search
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _search = v),
            decoration: InputDecoration(
              hintText: 'Search stations or cities...',
              prefixIcon: const Icon(Icons.search),
              filled: true, fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
        ),
        // Filter chips
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: ['All', 'Fast', 'Standard', 'Battery Swap'].map((f) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(f),
                selected: _filter == f,
                selectedColor: AppColors.primary.withOpacity(0.15),
                labelStyle: TextStyle(color: _filter == f ? AppColors.primary : AppColors.onSurfaceVariant, fontWeight: FontWeight.w600),
                onSelected: (_) => setState(() => _filter = f),
              ),
            )).toList(),
          ),
        ),
        const SizedBox(height: 8),
        // Map
        SizedBox(
          height: 220,
          child: GoogleMap(
            initialCameraPosition: const CameraPosition(target: LatLng(12.97, 77.59), zoom: 5),
            markers: _stations.map((s) => Marker(
              markerId: MarkerId(s.id),
              position: s.latLng,
              icon: BitmapDescriptor.defaultMarkerWithHue(
                s.stationType == 'Fast Charger' ? BitmapDescriptor.hueBlue :
                s.isBatterySwapAvailable ? BitmapDescriptor.hueGreen : BitmapDescriptor.hueOrange,
              ),
              infoWindow: InfoWindow(title: s.name, snippet: '${s.stationType} · ${s.priceLabel}'),
            )).toSet(),
            myLocationEnabled: true,
          ),
        ),
        const SizedBox(height: 8),
        // List
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _stations.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _StationCard(station: _stations[i]),
          ),
        ),
      ]),
    );
  }
}

class _StationCard extends StatelessWidget {
  final Station station;
  const _StationCard({required this.station});

  Color get _typeColor => station.stationType == 'Fast Charger' ? AppColors.primary :
      station.isBatterySwapAvailable ? AppColors.secondary : AppColors.onSurfaceVariant;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(color: _typeColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(Icons.ev_station, color: _typeColor, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(station.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14), overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text('${station.city}, ${station.state}', style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12)),
          const SizedBox(height: 4),
          Row(children: [
            _Tag(station.stationType, _typeColor),
            const SizedBox(width: 6),
            _Tag(station.priceLabel, AppColors.secondary),
            if (station.isBatterySwapAvailable) ...[const SizedBox(width: 6), _Tag('Swap', Colors.orange)],
          ]),
        ])),
      ]),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label; final Color color;
  const _Tag(this.label, this.color);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
    child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
  );
}
