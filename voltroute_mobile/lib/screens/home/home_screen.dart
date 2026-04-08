import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../constants/colors.dart';
import '../../constants/data.dart';
import '../../providers/trip_provider.dart';
import '../../services/billing_service.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = FirebaseAuth.instance.currentUser;
    final tripsAsync = ref.watch(tripsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            floating: false, pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.gradientPrimary),
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(children: [
                      const Icon(Icons.bolt, color: Colors.white, size: 28),
                      const SizedBox(width: 8),
                      const Text('VoltRoute', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      CircleAvatar(
                        backgroundColor: Colors.white.withOpacity(0.2),
                        child: Text(
                          (user?.displayName ?? user?.email ?? 'U')[0].toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Text('Welcome back, ${user?.displayName ?? 'EV Driver'}!',
                        style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14)),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(delegate: SliverChildListDelegate([
              // Quick Plan Button
              _QuickPlanCard(onTap: () => context.go('/trip')),
              const SizedBox(height: 16),
              // Stats row
              tripsAsync.when(
                data: (trips) => _StatsRow(trips: trips),
                loading: () => const SizedBox(height: 80, child: Center(child: CircularProgressIndicator())),
                error: (_, __) => const SizedBox(),
              ),
              const SizedBox(height: 16),
              // Recent trips
              const Text('Recent Trips', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
              const SizedBox(height: 12),
              tripsAsync.when(
                data: (trips) => trips.isEmpty
                    ? _EmptyTrips(onTap: () => context.go('/trip'))
                    : Column(children: trips.take(3).map((t) => _TripCard(trip: t)).toList()),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const Text('Failed to load trips'),
              ),
              const SizedBox(height: 16),
              // Nearby stations teaser
              const Text('Charging Stations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
              const SizedBox(height: 12),
              SizedBox(
                height: 120,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: chargingStations.length > 5 ? 5 : chargingStations.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => _StationChip(station: chargingStations[i]),
                ),
              ),
              const SizedBox(height: 80),
            ])),
          ),
        ],
      ),
    );
  }
}

class _QuickPlanCard extends StatelessWidget {
  final VoidCallback onTap;
  const _QuickPlanCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppColors.gradientPrimary,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Row(children: [
          const Icon(Icons.route, color: Colors.white, size: 32),
          const SizedBox(width: 16),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Plan Your Trip', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
            Text('Calculate range, cost & charging stops', style: TextStyle(color: Colors.white70, fontSize: 12)),
          ])),
          const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
        ]),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final List trips;
  const _StatsRow({required this.trips});

  @override
  Widget build(BuildContext context) {
    final totalKm = trips.fold<double>(0, (s, t) => s + (t.distanceKm as double));
    final co2 = BillingService.calculateCO2Saved(totalKm);
    return Row(children: [
      _StatCard('${trips.length}', 'Trips', Icons.directions_car, AppColors.primary),
      const SizedBox(width: 12),
      _StatCard('${totalKm.toStringAsFixed(0)} km', 'Distance', Icons.speed, AppColors.secondary),
      const SizedBox(width: 12),
      _StatCard('${co2.toStringAsFixed(0)} kg', 'CO₂ Saved', Icons.eco, Colors.green),
    ].map((w) => Expanded(child: w)).toList().cast<Widget>());
  }
}

class _StatCard extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color;
  const _StatCard(this.value, this.label, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
      child: Column(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 14)),
        Text(label, style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 10)),
      ]),
    );
  }
}

class _TripCard extends StatelessWidget {
  final dynamic trip;
  const _TripCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
      child: Row(children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.route, color: AppColors.primary, size: 20)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${trip.source} → ${trip.destination}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14), overflow: TextOverflow.ellipsis),
          Text('${trip.distanceKm} km · ₹${trip.estimatedCost}', style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: trip.status == 'completed' ? AppColors.secondary.withOpacity(0.1) : AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(trip.status, style: TextStyle(
            color: trip.status == 'completed' ? AppColors.secondary : AppColors.primary,
            fontSize: 11, fontWeight: FontWeight.w600,
          )),
        ),
      ]),
    );
  }
}

class _StationChip extends StatelessWidget {
  final Map<String, dynamic> station;
  const _StationChip({required this.station});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.ev_station, color: AppColors.secondary, size: 20),
        const SizedBox(height: 6),
        Text(station['name'] as String, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 4),
        Text(station['city'] as String, style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 11)),
      ]),
    );
  }
}

class _EmptyTrips extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptyTrips({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: AppColors.surfaceContainer, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.primary.withOpacity(0.2), style: BorderStyle.solid)),
        child: const Column(children: [
          Icon(Icons.route_outlined, color: AppColors.primary, size: 40),
          SizedBox(height: 8),
          Text('No trips yet', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.onSurface)),
          Text('Tap to plan your first EV trip', style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12)),
        ]),
      ),
    );
  }
}
