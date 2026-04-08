import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/trip.dart';

class TripService {
  static final _db = FirebaseDatabase.instance;

  static String get _uid => FirebaseAuth.instance.currentUser!.uid;

  static Future<Trip> saveTrip(Map<String, dynamic> tripData) async {
    final newRef = _db.ref('users/$_uid/trips').push();
    final data = {
      ...tripData,
      'id': newRef.key,
      'userId': _uid,
      'createdAt': DateTime.now().toIso8601String(),
    };
    await newRef.set(data);
    return Trip.fromMap(data);
  }

  static Future<List<Trip>> getTrips() async {
    final snap = await _db.ref('users/$_uid/trips').get();
    if (!snap.exists) return [];
    final map = Map<String, dynamic>.from(snap.value as Map);
    final trips = map.entries
        .map((e) => Trip.fromMap({'id': e.key, ...Map<String, dynamic>.from(e.value as Map)}))
        .toList();
    trips.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return trips;
  }

  static Future<void> updateTrip(String tripId, Map<String, dynamic> updates) =>
      _db.ref('users/$_uid/trips/$tripId').update(updates);

  static Future<void> deleteTrip(String tripId) =>
      _db.ref('users/$_uid/trips/$tripId').remove();
}
