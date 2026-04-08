import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../constants/colors.dart';
import '../../constants/data.dart';
import '../../models/vehicle.dart';
import '../../providers/vehicle_provider.dart';
import '../../services/auth_service.dart';
import '../../services/vehicle_service.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = FirebaseAuth.instance.currentUser;
    final vehiclesAsync = ref.watch(vehiclesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white, elevation: 0,
        actions: [
          TextButton(
            onPressed: () async {
              await AuthService.signOut();
              if (context.mounted) context.go('/login');
            },
            child: const Text('Sign Out', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Profile card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(gradient: AppColors.gradientPrimary, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              CircleAvatar(
                radius: 28, backgroundColor: Colors.white.withOpacity(0.2),
                child: Text(
                  (user?.displayName ?? user?.email ?? 'U')[0].toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user?.displayName ?? 'EV Driver', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
                Text(user?.email ?? '', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
              ])),
            ]),
          ),
          const SizedBox(height: 20),
          // Vehicles section
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('My Vehicles', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
            TextButton.icon(
              onPressed: () => _showAddVehicleSheet(context, ref),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add'),
            ),
          ]),
          const SizedBox(height: 8),
          vehiclesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Text('Failed to load vehicles'),
            data: (vehicles) => vehicles.isEmpty
                ? _EmptyVehicles(onAdd: () => _showAddVehicleSheet(context, ref))
                : Column(children: vehicles.map((v) => _VehicleCard(
                    vehicle: v,
                    onDelete: () async {
                      await VehicleService.deleteVehicle(v.id);
                      ref.invalidate(vehiclesProvider);
                    },
                  )).toList()),
          ),
          const SizedBox(height: 20),
          // Settings
          const Text('Preferences', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
          const SizedBox(height: 8),
          _SettingsTile(Icons.location_on_outlined, 'Default State', 'Kerala', onTap: () {}),
          _SettingsTile(Icons.notifications_outlined, 'Notifications', 'Enabled', onTap: () {}),
          _SettingsTile(Icons.info_outline, 'App Version', '1.0.0', onTap: () {}),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }

  void _showAddVehicleSheet(BuildContext context, WidgetRef ref) {
    int selectedIdx = 0;
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(builder: (ctx, setState) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Add Vehicle', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            value: selectedIdx,
            decoration: InputDecoration(filled: true, fillColor: AppColors.surfaceContainer, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
            items: vehiclePresets.asMap().entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value['name'] as String))).toList(),
            onChanged: (v) => setState(() => selectedIdx = v!),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity, height: 48,
            child: ElevatedButton(
              onPressed: () async {
                final preset = vehiclePresets[selectedIdx];
                await VehicleService.addVehicle({
                  'vehicleName': preset['name'], 'type': preset['type'],
                  'batteryCapacity': preset['batteryCapacity'],
                  'efficiencyKmPerKwh': preset['efficiencyKmPerKwh'],
                  'fullRangeKm': preset['fullRangeKm'],
                  'connectorType': preset['connectorType'],
                });
                ref.invalidate(vehiclesProvider);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Add Vehicle', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 20),
        ]),
      )),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  final VoidCallback onDelete;
  const _VehicleCard({required this.vehicle, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
      child: Row(children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.electric_car, color: AppColors.primary, size: 22)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(vehicle.vehicleName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          Text('${vehicle.batteryCapacity} kWh · ${vehicle.fullRangeKm} km range', style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12)),
        ])),
        IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20), onPressed: onDelete),
      ]),
    );
  }
}

class _EmptyVehicles extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyVehicles({required this.onAdd});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onAdd,
    child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.surfaceContainer, borderRadius: BorderRadius.circular(12)),
      child: const Column(children: [
        Icon(Icons.electric_car, color: AppColors.primary, size: 36),
        SizedBox(height: 8),
        Text('No vehicles added', style: TextStyle(fontWeight: FontWeight.w600)),
        Text('Tap to add your EV', style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12)),
      ]),
    ),
  );
}

class _SettingsTile extends StatelessWidget {
  final IconData icon; final String title, subtitle;
  final VoidCallback onTap;
  const _SettingsTile(this.icon, this.title, this.subtitle, {required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
    child: ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(subtitle, style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 13)),
        const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
      ]),
      onTap: onTap,
    ),
  );
}
