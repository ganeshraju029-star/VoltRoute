import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/colors.dart';
import '../../providers/trip_provider.dart';

class BillingScreen extends ConsumerWidget {
  const BillingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(tripPlanProvider).result;
    if (result == null) return const Scaffold(body: Center(child: Text('No billing data')));

    final bill = result['bill'] as Map<String, dynamic>;
    final fuel = result['fuelComparison'] as Map<String, double>;
    final co2 = result['co2Saved'] as double;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Bill Details', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white, elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // Invoice header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(gradient: AppColors.gradientPrimary, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('VoltRoute', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
                const Icon(Icons.bolt, color: Colors.white, size: 28),
              ]),
              const SizedBox(height: 4),
              Text('Invoice: ${bill['invoiceNumber']}', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
              const SizedBox(height: 16),
              Text('₹${bill['totalAmount']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 40)),
              const Text('Total Amount', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
          ),
          const SizedBox(height: 16),
          // Trip info
          _Card(children: [
            const _SectionTitle('Trip Details'),
            _Row('Route', '${result['source']} → ${result['destination']}'),
            _Row('Distance', '${result['distanceKm']} km'),
            _Row('Duration', _formatDuration(result['durationMin'] as int)),
            _Row('Vehicle', result['vehicleName'] as String),
            _Row('State', result['state'] as String),
          ]),
          const SizedBox(height: 12),
          // Cost breakdown
          _Card(children: [
            const _SectionTitle('Cost Breakdown'),
            _Row('Energy Used', '${(result['energyNeededKwh'] as double).toStringAsFixed(2)} kWh'),
            _Row('Rate', '₹${bill['unitRate']}/kWh'),
            _Row('Charging Cost', '₹${bill['chargingCost']}'),
            _Row('Service Fee', '₹${bill['serviceFee']}'),
            const Divider(),
            _Row('Total', '₹${bill['totalAmount']}', bold: true, color: AppColors.primary),
          ]),
          const SizedBox(height: 12),
          // EV vs Fuel
          _Card(children: [
            const _SectionTitle('EV vs Fuel Savings'),
            _Row('EV Cost', '₹${fuel['evCost']?.toStringAsFixed(2)}', color: AppColors.secondary),
            _Row('Petrol Cost', '₹${fuel['petrolCost']?.toStringAsFixed(2)}', color: Colors.orange),
            _Row('Diesel Cost', '₹${fuel['dieselCost']?.toStringAsFixed(2)}', color: Colors.grey),
            const Divider(),
            _Row('You save vs Petrol', '₹${fuel['savingsVsPetrol']?.toStringAsFixed(2)}', bold: true, color: AppColors.secondary),
          ]),
          const SizedBox(height: 12),
          // CO2
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              const Icon(Icons.eco, color: AppColors.secondary, size: 28),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('$co2 kg CO₂ Saved', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.secondary)),
                const Text('vs equivalent petrol vehicle', style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12)),
              ]),
            ]),
          ),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }

  String _formatDuration(int min) {
    final h = min ~/ 60; final m = min % 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }
}

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
  );
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.onSurfaceVariant)),
  );
}

class _Row extends StatelessWidget {
  final String label, value;
  final bool bold;
  final Color? color;
  const _Row(this.label, this.value, {this.bold = false, this.color});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 13)),
      Text(value, style: TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w500, fontSize: 13, color: color ?? AppColors.onSurface)),
    ]),
  );
}
