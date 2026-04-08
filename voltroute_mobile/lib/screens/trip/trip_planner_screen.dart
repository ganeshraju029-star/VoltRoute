import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../constants/colors.dart';
import '../../constants/data.dart';
import '../../models/vehicle.dart';
import '../../providers/trip_provider.dart';
import '../../services/routing_service.dart';
import '../../services/billing_service.dart';
import '../../services/trip_service.dart';

class TripPlannerScreen extends ConsumerStatefulWidget {
  const TripPlannerScreen({super.key});
  @override
  ConsumerState<TripPlannerScreen> createState() => _TripPlannerScreenState();
}

class _TripPlannerScreenState extends ConsumerState<TripPlannerScreen> {
  final _srcCtrl = TextEditingController();
  final _dstCtrl = TextEditingController();
  final _speech = SpeechToText();
  List<Map<String, dynamic>> _srcSuggestions = [], _dstSuggestions = [];
  bool _srcFocus = false, _dstFocus = false;
  int _vehicleIdx = 0;
  double _battery = 85;
  String _routeType = 'fastest';
  String? _selectedState = 'Kerala';

  Vehicle get _vehicle => Vehicle.fromPreset(vehiclePresets[_vehicleIdx]);

  @override
  void dispose() { _srcCtrl.dispose(); _dstCtrl.dispose(); super.dispose(); }

  Future<void> _autocomplete(String q, bool isSrc) async {
    final results = await RoutingService.autocomplete(q);
    setState(() { if (isSrc) _srcSuggestions = results; else _dstSuggestions = results; });
  }

  Future<void> _planTrip() async {
    final notifier = ref.read(tripPlanProvider.notifier);
    final state = ref.read(tripPlanProvider);
    if (state.srcLat == null || state.dstLat == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select source and destination from suggestions')));
      return;
    }
    notifier.setLoading(true);
    try {
      final route = await RoutingService.getRoute(state.srcLat!, state.srcLng!, state.dstLat!, state.dstLng!);
      if (route == null) throw Exception('Could not calculate route');
      final distKm = route['distanceKm'] as double;
      final durMin = route['durationMin'] as int;
      final energy = BillingService.calculateEnergyNeeded(distKm, _vehicle.efficiencyKmPerKwh);
      final rate = stateRates[_selectedState]!['publicRate']!;
      final bill = BillingService.generateBill(energy, rate);
      final battEnd = BillingService.calculateBatteryEnd(_battery, energy, _vehicle.batteryCapacity);
      final reachable = BillingService.checkReachability(_battery, _vehicle.fullRangeKm, distKm);
      final fuel = BillingService.compareFuelCost(distKm, bill['totalAmount'] as double);
      final co2 = BillingService.calculateCO2Saved(distKm);
      notifier.setResult({
        'distanceKm': distKm, 'durationMin': durMin,
        'energyNeededKwh': energy, 'batteryEndPercent': battEnd,
        'isReachable': reachable, 'bill': bill, 'fuelComparison': fuel,
        'co2Saved': co2, 'vehicleName': _vehicle.vehicleName,
        'routeType': _routeType, 'state': _selectedState,
        'source': state.source, 'destination': state.destination,
        'batteryStartPercent': _battery,
      }, route['polylinePoints']);
      if (mounted) context.push('/map');
    } catch (e) {
      notifier.setLoading(false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _startVoice() async {
    final available = await _speech.initialize();
    if (!available) return;
    await _speech.listen(onResult: (r) {
      final text = r.recognizedWords;
      final match = RegExp(r'(?:from|plan trip from)\s+(.+?)\s+to\s+(.+)', caseSensitive: false).firstMatch(text);
      if (match != null) {
        _srcCtrl.text = match.group(1)!.trim();
        _dstCtrl.text = match.group(2)!.trim();
        _autocomplete(_srcCtrl.text, true);
        _autocomplete(_dstCtrl.text, false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final planState = ref.watch(tripPlanProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Plan Trip', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white, elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.mic, color: AppColors.primary), onPressed: _startVoice, tooltip: 'Voice input'),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Source
          _LocationField(
            controller: _srcCtrl, label: 'Source', icon: Icons.location_on, color: AppColors.primary,
            suggestions: _srcSuggestions,
            onChanged: (v) { _autocomplete(v, true); ref.read(tripPlanProvider.notifier).setSource(v); },
            onSelect: (s) {
              _srcCtrl.text = s['name']; _srcSuggestions = [];
              ref.read(tripPlanProvider.notifier).setSource(s['name'], lat: s['lat'], lng: s['lng']);
              setState(() {});
            },
          ),
          const SizedBox(height: 8),
          Center(child: IconButton(
            icon: const Icon(Icons.swap_vert, color: AppColors.primary),
            onPressed: () {
              final tmp = _srcCtrl.text; _srcCtrl.text = _dstCtrl.text; _dstCtrl.text = tmp;
            },
          )),
          const SizedBox(height: 8),
          // Destination
          _LocationField(
            controller: _dstCtrl, label: 'Destination', icon: Icons.flag, color: AppColors.secondary,
            suggestions: _dstSuggestions,
            onChanged: (v) { _autocomplete(v, false); ref.read(tripPlanProvider.notifier).setDestination(v); },
            onSelect: (s) {
              _dstCtrl.text = s['name']; _dstSuggestions = [];
              ref.read(tripPlanProvider.notifier).setDestination(s['name'], lat: s['lat'], lng: s['lng']);
              setState(() {});
            },
          ),
          const SizedBox(height: 20),
          // Vehicle selector
          const Text('Vehicle', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.onSurfaceVariant, fontSize: 12)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _vehicleIdx, isExpanded: true,
                items: vehiclePresets.asMap().entries.map((e) => DropdownMenuItem(
                  value: e.key,
                  child: Text('${e.value['name']} (${e.value['batteryCapacity']} kWh)', overflow: TextOverflow.ellipsis),
                )).toList(),
                onChanged: (v) => setState(() => _vehicleIdx = v!),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Battery slider
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Battery Level', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.onSurfaceVariant, fontSize: 12)),
            Text('${_battery.round()}%', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
          ]),
          Slider(
            value: _battery, min: 0, max: 100, divisions: 20,
            activeColor: AppColors.primary,
            onChanged: (v) => setState(() => _battery = v),
          ),
          const SizedBox(height: 16),
          // State selector
          const Text('Charging State', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.onSurfaceVariant, fontSize: 12)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedState, isExpanded: true,
                items: stateRates.keys.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => _selectedState = v),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Route preference
          const Text('Route Preference', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.onSurfaceVariant, fontSize: 12)),
          const SizedBox(height: 8),
          Row(children: ['fastest', 'ev_friendly', 'cheapest'].map((p) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(p == 'ev_friendly' ? 'EV Friendly' : p[0].toUpperCase() + p.substring(1)),
              selected: _routeType == p,
              selectedColor: AppColors.primary.withOpacity(0.15),
              labelStyle: TextStyle(color: _routeType == p ? AppColors.primary : AppColors.onSurfaceVariant, fontWeight: FontWeight.w600),
              onSelected: (_) => setState(() => _routeType = p),
            ),
          )).toList()),
          const SizedBox(height: 24),
          // Plan button
          SizedBox(
            width: double.infinity, height: 52,
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: AppColors.gradientPrimary, borderRadius: BorderRadius.circular(12)),
              child: ElevatedButton.icon(
                onPressed: planState.isLoading ? null : _planTrip,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                icon: planState.isLoading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.bolt, color: Colors.white),
                label: Text(planState.isLoading ? 'Calculating...' : '⚡ Plan Trip',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ),
          ),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }
}

class _LocationField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final Color color;
  final List<Map<String, dynamic>> suggestions;
  final ValueChanged<String> onChanged;
  final ValueChanged<Map<String, dynamic>> onSelect;

  const _LocationField({
    required this.controller, required this.label, required this.icon,
    required this.color, required this.suggestions,
    required this.onChanged, required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.onSurfaceVariant, fontSize: 12)),
      const SizedBox(height: 6),
      TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: color),
          hintText: 'Enter $label',
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
      if (suggestions.isNotEmpty)
        Container(
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)]),
          child: Column(children: suggestions.map((s) => ListTile(
            dense: true,
            leading: Icon(Icons.location_on, color: color, size: 18),
            title: Text(s['name'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            subtitle: Text((s['fullName'] as String).split(',').take(2).join(','), style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis),
            onTap: () => onSelect(s),
          )).toList()),
        ),
    ]);
  }
}
