import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/vehicle.dart';
import '../services/vehicle_service.dart';

final vehiclesProvider = FutureProvider<List<Vehicle>>((ref) => VehicleService.getVehicles());
