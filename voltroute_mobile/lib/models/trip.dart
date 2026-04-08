class Trip {
  final String id;
  final String source;
  final String destination;
  final double distanceKm;
  final int durationMin;
  final double batteryStartPercent;
  final double batteryEndPercent;
  final double energyNeededKwh;
  final double estimatedCost;
  final String routeType;
  final String status;
  final String vehicleName;
  final String createdAt;

  const Trip({
    required this.id,
    required this.source,
    required this.destination,
    required this.distanceKm,
    required this.durationMin,
    required this.batteryStartPercent,
    required this.batteryEndPercent,
    required this.energyNeededKwh,
    required this.estimatedCost,
    required this.routeType,
    required this.status,
    required this.vehicleName,
    required this.createdAt,
  });

  factory Trip.fromMap(Map<dynamic, dynamic> map) => Trip(
    id: map['id']?.toString() ?? '',
    source: map['source']?.toString() ?? '',
    destination: map['destination']?.toString() ?? '',
    distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0,
    durationMin: (map['durationMin'] as num?)?.toInt() ?? 0,
    batteryStartPercent: (map['batteryStartPercent'] as num?)?.toDouble() ?? 0,
    batteryEndPercent: (map['batteryEndPercent'] as num?)?.toDouble() ?? 0,
    energyNeededKwh: (map['energyNeededKwh'] as num?)?.toDouble() ?? 0,
    estimatedCost: (map['estimatedCost'] as num?)?.toDouble() ?? 0,
    routeType: map['routeType']?.toString() ?? 'fastest',
    status: map['status']?.toString() ?? 'planned',
    vehicleName: map['vehicleName']?.toString() ?? '',
    createdAt: map['createdAt']?.toString() ?? '',
  );

  Map<String, dynamic> toMap() => {
    'id': id, 'source': source, 'destination': destination,
    'distanceKm': distanceKm, 'durationMin': durationMin,
    'batteryStartPercent': batteryStartPercent, 'batteryEndPercent': batteryEndPercent,
    'energyNeededKwh': energyNeededKwh, 'estimatedCost': estimatedCost,
    'routeType': routeType, 'status': status,
    'vehicleName': vehicleName, 'createdAt': createdAt,
  };

  String get formattedDuration {
    final h = durationMin ~/ 60;
    final m = durationMin % 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }
}
