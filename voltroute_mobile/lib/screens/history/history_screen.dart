import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/colors.dart';
import '../../models/trip.dart';
import '../../providers/trip_provider.dart';
import '../../services/trip_service.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripsAsync = ref.watch(tripsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Trip History', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white, elevation: 0,
      ),
      body: tripsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (trips) => trips.isEmpty
            ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.history, size: 64, color: AppColors.onSurfaceVariant),
                SizedBox(height: 12),
                Text('No trips yet', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.onSurface)),
                Text('Plan your first trip!', style: TextStyle(color: AppColors.onSurfaceVariant)),
              ]))
            : RefreshIndicator(
                onRefresh: () async => ref.invalidate(tripsProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: trips.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _TripHistoryCard(
                    trip: trips[i],
                    onDelete: () async {
                      await TripService.deleteTrip(trips[i].id);
                      ref.invalidate(tripsProvider);
                    },
                  ),
                ),
              ),
      ),
    );
  }
}

class _TripHistoryCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback onDelete;
  const _TripHistoryCard({required this.trip, required this.onDelete});

  Color get _statusColor => trip.status == 'completed' ? AppColors.secondary : AppColors.primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: _statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(Icons.route, color: _statusColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${trip.source} → ${trip.destination}',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15), overflow: TextOverflow.ellipsis),
            Text(trip.vehicleName, style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: _statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Text(trip.status, style: TextStyle(color: _statusColor, fontSize: 11, fontWeight: FontWeight.w600)),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          _Stat(Icons.straighten, '${trip.distanceKm} km'),
          const SizedBox(width: 16),
          _Stat(Icons.access_time, trip.formattedDuration),
          const SizedBox(width: 16),
          _Stat(Icons.bolt, '${trip.energyNeededKwh} kWh'),
          const Spacer(),
          Text('₹${trip.estimatedCost.toStringAsFixed(0)}',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.primary)),
        ]),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(_formatDate(trip.createdAt), style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 11)),
          GestureDetector(
            onTap: () => showDialog(context: context, builder: (_) => AlertDialog(
              title: const Text('Delete Trip'),
              content: const Text('Are you sure you want to delete this trip?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                TextButton(onPressed: () { Navigator.pop(context); onDelete(); }, child: const Text('Delete', style: TextStyle(color: AppColors.error))),
              ],
            )),
            child: const Text('Delete', style: TextStyle(color: AppColors.error, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ]),
      ]),
    );
  }

  String _formatDate(String iso) {
    try {
      final d = DateTime.parse(iso);
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) { return iso; }
  }
}

class _Stat extends StatelessWidget {
  final IconData icon; final String label;
  const _Stat(this.icon, this.label);
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 14, color: AppColors.onSurfaceVariant),
    const SizedBox(width: 3),
    Text(label, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
  ]);
}
