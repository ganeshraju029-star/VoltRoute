import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/vehicle.dart';

class VehicleService {
  static final _db = FirebaseDatabase.instance;
  static String get _uid => FirebaseAuth.instance.currentUser!.uid;

  static Future<List<Vehicle>> getVehicles() async {
    final snap = await _db.ref('users/$_uid/vehicles').get();
    if (!snap.exists) return [];
    final map = Map<String, dynamic>.from(snap.value as Map);
    return map.entries
        .map((e) => Vehicle.fromMap({'id': e.key, ...Map<String, dynamic>.from(e.value as Map)}))
        .toList();
  }

  static Future<Vehicle> addVehicle(Map<String, dynamic> data) async {
    final newRef = _db.ref('users/$_uid/vehicles').push();
    final vehicleData = {
      ...data,
      'id': newRef.key,
      'userId': _uid,
      'createdAt': DateTime.now().toIso8601String(),
    };
    await newRef.set(vehicleData);
    return Vehicle.fromMap(vehicleData);
  }

  static Future<void> deleteVehicle(String vehicleId) =>
      _db.ref('users/$_uid/vehicles/$vehicleId').remove();
}
